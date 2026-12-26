# --------------------------------------------------
# LOCALS: Application configuration and bootstrap
# --------------------------------------------------

locals {
  app_dir    = "${path.module}/../../intern-task-app"
  dockerfile = file("${local.app_dir}/Dockerfile")

  # Extract the exposed application port from Dockerfile.
  app_port = tonumber(regex("(?m)^EXPOSE\\s+(\\d+)", local.dockerfile)[0])

  service_unit = <<-UNIT
    [Unit]
    Description=intern-task-app container
    Requires=docker.service
    After=docker.service

    [Service]
    ExecStartPre=-/usr/bin/docker rm -f intern-task-app
    ExecStart=/usr/bin/docker run --name intern-task-app --network host --read-only --cap-drop ALL --security-opt no-new-privileges:true -e PORT=${local.app_port} intern-task-app:local
    ExecStop=-/usr/bin/docker stop intern-task-app
    ExecStopPost=-/usr/bin/docker rm -f intern-task-app
    Restart=always
    RestartSec=5

    [Install]
    WantedBy=multi-user.target
  UNIT

  setup_script = <<-SCRIPT
    set -eux

    # Configure host firewall
    ufw default deny incoming
    ufw default allow outgoing
    ufw allow ${local.app_port}/tcp
    ufw allow from ${var.ssh_allowed_cidr} to any port 22 proto tcp
    ufw --force enable

    # Start Docker
    systemctl enable --now docker

    # Build the actual application image
    docker build -t intern-task-app:local /opt/intern-task-app

    # Enable application service
    systemctl daemon-reload
    systemctl enable --now intern-task-app
  SCRIPT

  admin = merge(
    {
      name        = var.admin_user
      groups      = ["sudo"]
      shell       = "/bin/bash"
      sudo        = "ALL=(ALL) NOPASSWD:ALL"
      lock_passwd = true
    },
    {
      for k in ["ssh_authorized_keys"] :
      k => [var.ssh_public_key]
      if var.ssh_public_key != null && trimspace(var.ssh_public_key) != ""
    }
  )

  cloud_config = {
    bootcmd = [
      ["mkdir", "-p", "/opt/intern-task-app/app"]
    ]

    users          = [local.admin]
    package_update = true
    packages       = ["docker.io", "ufw"]

    write_files = [
      {
        path     = "/opt/intern-task-app/Dockerfile"
        encoding = "b64"
        content  = base64encode(local.dockerfile)
      },
      {
        path     = "/opt/intern-task-app/app/app.py"
        encoding = "b64"
        content  = filebase64("${local.app_dir}/app/app.py")
      },
      {
        path     = "/etc/systemd/system/intern-task-app.service"
        encoding = "b64"
        content  = base64encode(local.service_unit)
      }
    ]

    runcmd = [
      ["bash", "-c", local.setup_script]
    ]
  }
}


# VPC

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# ----------------------------------------
# PUBLIC SUBNET

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.subnet_cidr
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-subnet"
  }
}

# ----------------------------------------
# INTERNET GATEWAY

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# ----------------------------------------
# ROUTE TABLE

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# ----------------------------------------
# SECURITY GROUP

resource "aws_security_group" "app" {
  name        = "${var.project_name}-sg"
  description = "Restricted SSH and public application access"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.app.id
  description       = "SSH from approved IP only"

  cidr_ipv4   = var.ssh_allowed_cidr
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app" {
  security_group_id = aws_security_group.app.id
  description       = "Public application access"

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = local.app_port
  to_port     = local.app_port
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.app.id
  description       = "Allow outbound traffic"

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

# ----------------------------------------
# EC2 INSTANCE

resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app.id]

  user_data = "#cloud-config\n${yamlencode(local.cloud_config)}"

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  depends_on = [
    aws_route_table_association.public
  ]

  lifecycle {
    ignore_changes = [user_data]
  }

  tags = {
    Name = "${var.project_name}-app"
  }
}

# ----------------------------------------
# OUTPUTS

output "public_ip" {
  description = "Public IPv4 address of the application EC2 instance."
  value       = aws_instance.app.public_ip
}

output "app_port" {
  description = "Port exposed by the application."
  value       = local.app_port
}