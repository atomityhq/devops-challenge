terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region                      = var.aws_region
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "app" {
  name   = "intern-task-app-sg"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  ingress {
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true
  key_name                    = var.key_name

  metadata_options {
    http_tokens = "required"
  }

  user_data = <<-EOF
    #!/usr/bin/env bash
    set -euo pipefail

    useradd -m -s /bin/bash appuser
    echo "appuser ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/appuser
    chmod 0440 /etc/sudoers.d/appuser

    export DEBIAN_FRONTEND=noninteractive
    apt-get update -y
    apt-get install -y docker.io ufw

    systemctl enable --now docker
    usermod -aG docker appuser

    mkdir -p /opt/intern-task-app/app
    echo "${filebase64("${path.module}/../../intern-task-app/Dockerfile")}" | base64 -d > /opt/intern-task-app/Dockerfile
    echo "${filebase64("${path.module}/../../intern-task-app/app/app.py")}" | base64 -d > /opt/intern-task-app/app/app.py

    docker build -t intern-task-app:local /opt/intern-task-app

    cat <<UNIT > /etc/systemd/system/intern-task-app.service
    [Unit]
    Description=Intern Task App Container
    After=docker.service
    Requires=docker.service

    [Service]
    Restart=always
    ExecStartPre=-/usr/bin/docker rm -f intern-task-app
    ExecStart=/usr/bin/docker run --rm --name intern-task-app -p ${var.app_port}:${var.app_port} -e PORT=${var.app_port} intern-task-app:local
    ExecStop=/usr/bin/docker stop intern-task-app

    [Install]
    WantedBy=multi-user.target
    UNIT

    systemctl daemon-reload
    systemctl enable --now intern-task-app.service

    ufw default deny incoming
    ufw default allow outgoing
    ufw allow from ${var.ssh_cidr} to any port 22 proto tcp
    ufw allow ${var.app_port}/tcp
    ufw --force enable
  EOF

  lifecycle {
    ignore_changes = [user_data]
  }
}
