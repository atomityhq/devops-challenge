terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
  }
}

provider "aws" {
  region = var.region

  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
  skip_metadata_api_check     = true
}

variable "region" {
  default = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu 24.04 x86_64 AMI"
  default     = "ami-04b4f1a9cf54c11d0"
}

variable "ssh_cidr" {
  type = string

  validation {
    condition     = try(cidrnetmask(var.ssh_cidr) != "0.0.0.0", false)
    error_message = "SSH requires a valid IPv4 CIDR other than /0."
  }
}

locals {
  app_dir  = "${path.module}/../../intern-task-app"
  app_port = 5000
}

resource "aws_vpc" "app" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.app.id
  cidr_block = "10.0.1.0/24"
}

resource "aws_internet_gateway" "app" {
  vpc_id = aws_vpc.app.id
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.app.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.app.id
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "app" {
  vpc_id = aws_vpc.app.id

  ingress {
    protocol    = "tcp"
    from_port   = local.app_port
    to_port     = local.app_port
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol    = "tcp"
    from_port   = 22
    to_port     = 22
    cidr_blocks = [var.ssh_cidr]
  }

  dynamic "egress" {
    for_each = [80, 443]
    content {
      protocol    = "tcp"
      from_port   = egress.value
      to_port     = egress.value
      cidr_blocks = ["0.0.0.0/0"]
    }
  }
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.app.id]

  depends_on = [aws_route_table_association.public]

  metadata_options { http_tokens = "required" }
  root_block_device { encrypted = true }

  user_data = <<-BASH
    #!/bin/bash
    set -euo pipefail

    export DEBIAN_FRONTEND=noninteractive
    apt-get -o Acquire::Retries=3 update
    apt-get -o Acquire::Retries=3 install -y --no-install-recommends docker.io ufw sudo

    useradd --create-home --shell /bin/bash appadmin
    echo 'appadmin ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/appadmin
    chmod 0440 /etc/sudoers.d/appadmin
    visudo -cf /etc/sudoers.d/appadmin

    ufw default deny incoming
    ufw allow ${local.app_port}/tcp
    ufw --force enable

    systemctl enable --now docker.service

    install -d /opt/intern-task-app/app
    cd /opt/intern-task-app
    echo '${filebase64("${local.app_dir}/Dockerfile")}' | base64 --decode > Dockerfile
    echo '${filebase64("${local.app_dir}/app/app.py")}' | base64 --decode > app/app.py
    docker build -t intern-task-app:local .

    cat > /etc/systemd/system/intern-task-app.service <<'UNIT'
    [Unit]
    Description=Intern task HTTP app
    Requires=docker.service
    After=docker.service ufw.service
    PartOf=docker.service

    [Service]
    ExecStartPre=-/usr/bin/docker rm -f intern-task-app
    ExecStart=/usr/bin/docker run --rm --name intern-task-app \
        --network host --env PORT=${local.app_port} \
        --cap-drop ALL --read-only --security-opt no-new-privileges \
        intern-task-app:local
    ExecStop=/usr/bin/docker stop -t 10 intern-task-app
    Restart=always
    RestartSec=5

    [Install]
    WantedBy=multi-user.target
    UNIT

    systemctl daemon-reload
    systemctl enable --now intern-task-app.service
  BASH

  lifecycle {
    ignore_changes = [user_data]
  }
}

output "public_ip" {
  value = aws_instance.app.public_ip
}

output "app_port" {
  value = local.app_port
}
