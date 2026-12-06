locals {
  app_src    = "${path.module}/../../intern-task-app"
  dockerfile = file("${local.app_src}/Dockerfile")

  app_port = tonumber(regex("(?m)^ENV PORT=([0-9]+)\\s*$", local.dockerfile)[0])

  admin_user = merge(
    {
      name        = var.admin_username
      shell       = "/bin/bash"
      sudo        = "ALL=(ALL) NOPASSWD:ALL"
      lock_passwd = true
    },
    var.ssh_public_key == null ? {} : { ssh_authorized_keys = [var.ssh_public_key] },
  )

  cloud_config = {
    users = ["default", local.admin_user]

    package_update = true
    packages       = ["docker.io", "ufw"]

    write_files = [
      {
        path        = "/opt/intern-task-app/Dockerfile"
        permissions = "0644"
        content     = local.dockerfile
      },
      {
        path        = "/opt/intern-task-app/app/app.py"
        permissions = "0644"
        content     = file("${local.app_src}/app/app.py")
      },
      {
        path        = "/etc/systemd/system/intern-task-app.service"
        permissions = "0644"
        content     = file("${path.module}/files/intern-task-app.service")
      },
    ]

    runcmd = [
      ["ufw", "default", "deny", "incoming"],
      ["ufw", "default", "allow", "outgoing"],
      ["ufw", "allow", "from", var.ssh_cidr, "to", "any", "port", "22", "proto", "tcp"],
      ["ufw", "allow", "${local.app_port}/tcp"],
      ["ufw", "--force", "enable"],

      ["systemctl", "enable", "--now", "docker.service"],
      ["systemctl", "daemon-reload"],
      ["systemctl", "enable", "--now", "intern-task-app.service"],
    ]
  }
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${var.name}-vpc" }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = { Name = "${var.name}-igw" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  map_public_ip_on_launch = true

  tags = { Name = "${var.name}-public" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = { Name = "${var.name}-public" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "app" {
  name        = "${var.name}-app"
  description = "SSH from one CIDR, app port from anywhere"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "${var.name}-app" }
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.app.id
  description       = "SSH from the admin CIDR only"
  cidr_ipv4         = var.ssh_cidr
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "app" {
  security_group_id = aws_security_group.app.id
  description       = "intern-task-app"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = local.app_port
  to_port           = local.app_port
}

resource "aws_vpc_security_group_egress_rule" "http" {
  security_group_id = aws_security_group.app.id
  description       = "apt"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "https" {
  security_group_id = aws_security_group.app.id
  description       = "apt, Docker Hub"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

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

  tags = { Name = "${var.name}-app" }

  lifecycle {
    ignore_changes = [user_data]
  }
}
