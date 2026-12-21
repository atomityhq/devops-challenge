locals {
  app_dir = "${path.module}/../../intern-task-app"

  # Read from the Dockerfile so the firewall and security group follow it.
  app_port = tonumber(regex("(?m)^ENV PORT=(\\d+)$", file("${local.app_dir}/Dockerfile"))[0])

  cloud_config = {
    users = [{
      name                = var.admin_username
      shell               = "/bin/bash"
      sudo                = "ALL=(ALL) NOPASSWD:ALL"
      lock_passwd         = true
      ssh_authorized_keys = [var.admin_ssh_public_key]
    }]

    package_update = true
    packages       = ["docker.io", "ufw"]

    write_files = [
      {
        path    = "/opt/intern-task-app/Dockerfile"
        content = file("${local.app_dir}/Dockerfile")
      },
      {
        path    = "/opt/intern-task-app/app/app.py"
        content = file("${local.app_dir}/app/app.py")
      },
      {
        path    = "/etc/systemd/system/intern-task-app.service"
        content = file("${path.module}/files/intern-task-app.service")
      },
    ]

    runcmd = [
      ["ufw", "default", "deny", "incoming"],
      ["ufw", "default", "allow", "outgoing"],
      ["ufw", "allow", "22/tcp"],
      ["ufw", "allow", "${local.app_port}/tcp"],
      ["ufw", "--force", "enable"],
      ["systemctl", "enable", "--now", "docker.service"],
      ["systemctl", "daemon-reload"],
      ["systemctl", "enable", "--now", "intern-task-app.service"],
    ]
  }

  user_data = "#cloud-config\n${yamlencode(local.cloud_config)}"
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "intern-task-app" }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = { Name = "intern-task-app" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.subnet_cidr
  map_public_ip_on_launch = true

  tags = { Name = "intern-task-app-public" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = { Name = "intern-task-app-public" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "app" {
  name        = "intern-task-app"
  description = "SSH from one CIDR, the app port from anywhere"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "intern-task-app" }
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.app.id
  description       = "SSH from the admin CIDR"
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

# Bootstrap needs outbound access for apt and the base image pull.
resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.app.id
  description       = "All outbound"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true

  user_data = local.user_data

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_type = "gp3"
    encrypted   = true
  }

  tags = { Name = "intern-task-app" }

  # cloud-init runs only at first boot, so a new user_data cannot reach a
  # running instance anyway. Ignore it rather than replace the instance.
  lifecycle {
    ignore_changes = [user_data]
  }
}
