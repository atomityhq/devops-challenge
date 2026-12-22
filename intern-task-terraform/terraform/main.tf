# ---------- Terraform Configuration ----------

terraform {
  # Require Terraform 1.6 or later
  required_version = ">= 1.6"
  # Specify the AWS provider and version
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# ---------- AWS Provider Configuration ----------

provider "aws" {
  # Specify the AWS region to use for resources
  region = var.region

  # Skip certain validations to speed up Terraform operations
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true

  # Set default tags for all AWS resources created by this provider
  default_tags {
    tags = { Project = "intern-task-terraform" }
  }
}

# ---------- Local Variables ----------

locals {
  # Define the path to the application directory and read the Dockerfile content
  app_dir    = "${path.module}/../../intern-task-app"
  dockerfile = file("${local.app_dir}/Dockerfile")

  # Extract the application port from the Dockerfile using a regex pattern
  app_port = tonumber(regex("PORT=([0-9]+)", local.dockerfile)[0])

  # Define the systemd unit configuration for running the Docker container
  systemd_unit = <<-EOT
    [Unit]
    Description=intern-task-app container
    After=docker.service network-online.target
    Requires=docker.service

    [Service]
    Restart=always
    RestartSec=3
    ExecStartPre=-/usr/bin/docker rm -f intern-task-app
    ExecStart=/usr/bin/docker run --rm --name intern-task-app --network host --read-only intern-task-app:local
    ExecStop=/usr/bin/docker stop intern-task-app

    [Install]
    WantedBy=multi-user.target
  EOT

  # Define the user data for the EC2 instance
  user_data = "#cloud-config\n${yamlencode({
    # Update the package list and install Docker and UFW
    package_update = true
    packages       = ["docker.io", "ufw"]

    # Define the admin user with sudo privileges and SSH key authentication
    users = [{
      name                = var.admin_user
      shell               = "/bin/bash"
      groups              = ["sudo", "docker"]
      sudo                = "ALL=(ALL) NOPASSWD:ALL"
      lock_passwd         = true
      ssh_authorized_keys = var.ssh_public_key == "" ? [] : [var.ssh_public_key]
    }]

    # Define files to be written to the instance, including the Dockerfile, .dockerignore, app.py, and systemd unit file
    write_files = [
      { path = "/opt/intern-task-app/Dockerfile", encoding = "b64", content = filebase64("${local.app_dir}/Dockerfile") },
      { path = "/opt/intern-task-app/.dockerignore", encoding = "b64", content = filebase64("${local.app_dir}/.dockerignore") },
      { path = "/opt/intern-task-app/app/app.py", encoding = "b64", content = filebase64("${local.app_dir}/app/app.py") },
      { path = "/etc/systemd/system/intern-task-app.service", content = local.systemd_unit },
    ]

    # Define commands to run on instance initialization, including enabling Docker, building the Docker image, configuring UFW, and starting the systemd service
    runcmd = [
      ["systemctl", "enable", "--now", "docker"],
      ["docker", "build", "-t", "intern-task-app:local", "/opt/intern-task-app"],
      ["ufw", "default", "deny", "incoming"],
      ["ufw", "default", "allow", "outgoing"],
      ["ufw", "allow", "22/tcp"],
      ["ufw", "allow", "${local.app_port}/tcp"],
      ["ufw", "--force", "enable"],
      ["systemctl", "daemon-reload"],
      ["systemctl", "enable", "--now", "intern-task-app.service"],
    ]
  })}"
}

# ---------- Networking and Security ----------

# Define the main VPC with DNS support and hostnames enabled
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "intern-task" }
}

# Define the Internet Gateway for the VPC
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "intern-task" }
}

# Define the public subnet within the VPC, enabling public IP assignment on launch
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.subnet_cidr
  map_public_ip_on_launch = true
  tags                    = { Name = "intern-task-public" }
}

# Define the route table for the public subnet, routing all traffic to the Internet Gateway
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = { Name = "intern-task-public" }
}

# Associate the public subnet with the public route table
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Define the security group, allowing SSH access from a specific CIDR and application port access from anywhere
resource "aws_security_group" "app" {
  name_prefix = "intern-task-"
  description = "SSH from one CIDR, app port from anywhere"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH from admin CIDR only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  ingress {
    description = "intern-task-app"
    from_port   = local.app_port
    to_port     = local.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    create_before_destroy = true
  }
}

# ---------- Instance ----------

# Define the EC2 instance, specifying the AMI, instance type, subnet, security group, user data, and metadata options. The root block device is encrypted, and changes to user data are ignored in the lifecycle.
resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true
  user_data                   = local.user_data

  metadata_options {
    http_tokens = "required" # IMDSv2 only
  }

  root_block_device {
    encrypted = true
  }

  tags = { Name = "intern-task-app" }

  lifecycle {
    ignore_changes = [user_data]
  }
}
