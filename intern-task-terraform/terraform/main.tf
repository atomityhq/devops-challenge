locals {
  app_dir = "${path.module}/../../intern-task-app"

  # The instance builds the same Dockerfile and app.py as the other task.
  # Line endings are normalised so a Windows checkout (core.autocrlf) renders
  # byte-for-byte the same user_data as a Linux one.
  dockerfile = replace(file("${local.app_dir}/Dockerfile"), "\r\n", "\n")
  app_source = replace(file("${local.app_dir}/app/app.py"), "\r\n", "\n")

  # The app's port is whatever the Dockerfile says, not a free choice here.
  # Anchored to the start of a line so a comment cannot match.
  app_port = tonumber(regex("(?m)^ENV PORT=([0-9]+)", local.dockerfile)[0])
}

# --- Network: a subnet is only public with an IGW and a route to it ---

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "intern-task" }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = { Name = "intern-task" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = { Name = "intern-task-public" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = { Name = "intern-task-public" }
}

resource "aws_route" "internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# --- Security group: SSH from one CIDR, the app port from anywhere ---

resource "aws_security_group" "app" {
  name        = "intern-task-app"
  description = "SSH from one CIDR, app port from anywhere"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "intern-task-app" }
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

# A security group managed by Terraform has no egress unless it is written
# down. The instance only needs HTTP/HTTPS out: apt and the base image pull.
# The VPC DNS resolver and NTP are not filtered by security groups.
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
  description       = "apt, base image pull"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

# --- Instance ---

resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app.id]

  # CRLF normalised here too: the template itself is checked out with CRLF
  # on Windows.
  user_data = replace(templatefile("${path.module}/cloud-init.yaml.tftpl", {
    dockerfile_b64 = base64encode(local.dockerfile)
    app_b64        = base64encode(local.app_source)
    app_port       = local.app_port
    ssh_public_key = var.ssh_public_key
  }), "\r\n", "\n")

  # IMDSv2 only. Tags are readable from instance metadata, so the instance
  # can read SshCidr without credentials.
  metadata_options {
    http_endpoint          = "enabled"
    http_tokens            = "required"
    instance_metadata_tags = "enabled"
  }

  # Same size as the Ubuntu AMI's snapshot; gp3 is cheaper than gp2.
  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
  }

  # SshCidr feeds ufw's SSH rule on the instance (see ssh-cidr-sync in the
  # template). Tags update in place, so a new ssh_cidr reaches a running
  # instance without touching user_data.
  tags = {
    Name    = "intern-task-app"
    SshCidr = var.ssh_cidr
  }

  # cloud-init installs packages and pulls the base image on first boot, so
  # the route to the internet must exist before the instance starts. Nothing
  # in the instance's arguments refers to these, so Terraform cannot infer it.
  depends_on = [
    aws_route.internet,
    aws_route_table_association.public,
  ]

  # user_data only runs on first boot. Ignoring later changes keeps a plan
  # from stopping (or replacing) a running instance for a script that would
  # not run again anyway. To roll out a new bootstrap on purpose:
  #   terraform apply -replace=aws_instance.app
  lifecycle {
    ignore_changes = [user_data]
  }
}
