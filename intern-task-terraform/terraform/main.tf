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
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  ingress {
    from_port   = 5000
    to_port     = 5000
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
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app.id]

  user_data = <<-EOT
    #cloud-config
    users:
      - name: deploy
        shell: /bin/bash
        sudo: ALL=(ALL) NOPASSWD:ALL
    packages:
      - docker.io
      - ufw
    write_files:
      - path: /opt/app/Dockerfile
        encoding: b64
        content: ${base64encode(file("${path.module}/../../intern-task-app/Dockerfile"))}
      - path: /opt/app/app/app.py
        encoding: b64
        content: ${base64encode(file("${path.module}/../../intern-task-app/app/app.py"))}
      - path: /etc/systemd/system/app.service
        content: |
          [Unit]
          After=docker.service
          Requires=docker.service
          [Service]
          ExecStart=/usr/bin/docker run --rm --name app -p 5000:5000 intern-task-app:local
          Restart=always
          [Install]
          WantedBy=multi-user.target
    runcmd:
      - systemctl enable --now docker
      - docker build -t intern-task-app:local /opt/app
      - ufw allow 5000/tcp
      - ufw --force enable
      - systemctl enable --now app
  EOT

  depends_on = [aws_route_table_association.public]

  lifecycle {
    ignore_changes = [user_data]
  }
}