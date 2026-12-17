locals {
  app_path = "${path.module}/../../intern-task-app"
  app_port = tonumber(regex("(?m)^EXPOSE[ \\t]+([0-9]+)[ \\t]*$", file("${local.app_path}/Dockerfile"))[0])
  user_data = templatefile("${path.module}/cloud-init.yaml.tftpl", {
    app_port   = local.app_port
    dockerfile = filebase64("${local.app_path}/Dockerfile")
    app_source = filebase64("${local.app_path}/app/app.py")
  })
}

resource "aws_vpc" "app" {
  cidr_block           = "10.42.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "intern-task" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.app.id
  cidr_block              = "10.42.1.0/24"
  map_public_ip_on_launch = true
  tags                    = { Name = "intern-task-public" }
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
  name        = "intern-task-app"
  description = "App HTTP and restricted SSH ingress"
  vpc_id      = aws_vpc.app.id

  ingress {
    description = "App HTTP"
    protocol    = "tcp"
    from_port   = local.app_port
    to_port     = local.app_port
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Restricted SSH at the AWS edge"
    protocol    = "tcp"
    from_port   = 22
    to_port     = 22
    cidr_blocks = [var.ssh_cidr]
  }

  egress {
    description = "Package and container image downloads; return traffic is stateful"
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.app.id]
  user_data                   = local.user_data
  tags                        = merge({ Name = "intern-task-app" }, var.tags)

  root_block_device {
    encrypted = true
  }

  metadata_options {
    http_tokens = "required"
  }

  lifecycle {
    ignore_changes = [user_data]
  }

  depends_on = [aws_route_table_association.public]
}
