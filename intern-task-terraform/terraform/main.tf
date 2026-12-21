locals {
  app_port = 5000
  tags     = merge(var.tags, { Project = "intern-task" })
  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    app_port   = local.app_port
    dockerfile = filebase64("${path.module}/../../intern-task-app/Dockerfile")
    app_source = filebase64("${path.module}/../../intern-task-app/app/app.py")
  })
}

resource "aws_vpc" "app" {
  cidr_block           = "10.42.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = merge(local.tags, { Name = "intern-task" })
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.app.id
  cidr_block              = "10.42.1.0/24"
  map_public_ip_on_launch = true
  tags                    = merge(local.tags, { Name = "intern-task-public" })
}

resource "aws_internet_gateway" "app" {
  vpc_id = aws_vpc.app.id
  tags   = local.tags
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.app.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.app.id
  }
  tags = local.tags
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "app" {
  name_prefix = "intern-task-"
  description = "App access and explicitly restricted SSH"
  vpc_id      = aws_vpc.app.id
  ingress {
    description = "Application"
    from_port   = local.app_port
    to_port     = local.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "Trusted SSH source; host policy remains app-only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }
  egress {
    description = "Bootstrap package and container downloads"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = local.tags
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true
  user_data                   = local.user_data
  user_data_replace_on_change = false

  # Bootstrap is first-boot-only. Updating source requires an intentional
  # replacement, not a stop/start that falsely promises to rerun cloud-init.
  lifecycle {
    ignore_changes = [user_data]
  }
  metadata_options {
    http_tokens = "required"
  }
  root_block_device {
    encrypted   = true
    volume_type = "gp3"
    volume_size = 12
  }
  tags       = merge(local.tags, { Name = "intern-task-app" })
  depends_on = [aws_route_table_association.public]
}
