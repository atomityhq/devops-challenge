locals {
  app_dir  = "${path.module}/../../intern-task-app"
  app_port = tonumber(regex("(?m)^EXPOSE +([0-9]+)", file("${local.app_dir}/Dockerfile"))[0])
}

resource "aws_vpc" "app" {
  cidr_block           = "10.42.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "intern-task-vpc" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.app.id
  cidr_block              = "10.42.1.0/24"
  map_public_ip_on_launch = true

  tags = { Name = "intern-task-public" }
}

resource "aws_internet_gateway" "app" {
  vpc_id = aws_vpc.app.id

  tags = { Name = "intern-task-igw" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.app.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.app.id
  }

  tags = { Name = "intern-task-public" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "app" {
  name        = "intern-task-app"
  description = "Public app port and SSH from a restricted source"
  vpc_id      = aws_vpc.app.id

  ingress {
    description = "SSH from trusted CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  ingress {
    description = "Application port"
    from_port   = local.app_port
    to_port     = local.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Outbound package downloads and container image pulls"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "intern-task-app-sg" }
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true
  key_name                    = var.key_name

  # The public route must be in place before cloud-init downloads packages.
  depends_on = [aws_route_table_association.public]

  user_data = replace(templatefile("${path.module}/bootstrap.sh.tftpl", {
    app_port       = local.app_port
    ssh_cidr       = var.ssh_cidr
    dockerfile_b64 = filebase64("${local.app_dir}/Dockerfile")
    app_b64        = filebase64("${local.app_dir}/app/app.py")
  }), "\r\n", "\n")

  # Cloud-init bootstraps only on the first boot. Avoid unexpected changes
  # or replacement from edits to the first-boot script.
  lifecycle {
    ignore_changes = [user_data]
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = { Name = var.instance_name }
}
