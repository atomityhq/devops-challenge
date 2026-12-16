locals {
  app_dir  = "${path.module}/../../intern-task-app"
  app_port = 5000 # Matches EXPOSE in the app Dockerfile.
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
  name        = "intern-task-app"
  description = "Restrict SSH and expose the app"
  vpc_id      = aws_vpc.app.id

  ingress {
    description = "SSH from the supplied IPv4 network"
    protocol    = "tcp"
    from_port   = 22
    to_port     = 22
    cidr_blocks = [cidrsubnet(var.ssh_cidr, 0, 0)]
  }

  ingress {
    description = "Public access to the app"
    protocol    = "tcp"
    from_port   = local.app_port
    to_port     = local.app_port
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Outbound access for package installation and Docker image pulls"
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.app.id]

  user_data = templatefile("${path.module}/bootstrap.sh.tftpl", {
    dockerfile_base64 = filebase64("${local.app_dir}/Dockerfile")
    app_base64        = filebase64("${local.app_dir}/app/app.py")
    app_port          = local.app_port
  })

  # Cloud-init runs this script at first boot. Keep existing instances when it changes.
  lifecycle {
    ignore_changes = [user_data]
  }

  depends_on = [aws_route_table_association.public]
}
