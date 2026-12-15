provider "aws" {
  region                      = var.region
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}

locals {
  app_source_b64 = base64encode(file("${path.module}/../../intern-task-app/app/app.py"))
  dockerfile_b64 = base64encode(file("${path.module}/../../intern-task-app/Dockerfile"))

  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    app_source_b64 = local.app_source_b64
    dockerfile_b64 = local.dockerfile_b64
    app_port       = var.app_port
  })
}

resource "aws_vpc" "main" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "intern-task-vpc" }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "intern-task-igw" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.20.1.0/24"
  map_public_ip_on_launch = true
  tags                    = { Name = "intern-task-public-subnet" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = { Name = "intern-task-public-rt" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "instance" {
  name        = "intern-task-instance-sg"
  description = "Only restricted SSH and the application port are inbound."
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH from the explicitly allowed single IP."
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  ingress {
    description = "Application HTTP port."
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Outbound access for package installation and image build."
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "intern-task-instance-sg" }
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.instance.id]
  associate_public_ip_address = true
  user_data                   = local.user_data

  # cloud-init runs on first boot only. Updating user_data later cannot
  # reconfigure a running host, so bootstrap changes require an intentional
  # replacement rather than an accidental one during unrelated edits.
  lifecycle {
    ignore_changes = [user_data]
  }

  tags = { Name = "intern-task-app" }
}
