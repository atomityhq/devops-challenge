locals {
  # Must match the Dockerfile from Task 1
  app_port = 5000
}

resource "aws_instance" "app" {
  # Operating system and server size
  ami           = var.ami_id
  instance_type = var.instance_type

  # Place the server inside our public subnet
  subnet_id = aws_subnet.public.id

  # Give the server a public IPv4 address
  associate_public_ip_address = true

  # Attach our security group
  vpc_security_group_ids = [
    aws_security_group.app.id
  ]

  # Prepare the startup script using the real Task 1 files
  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    app_port = local.app_port

    dockerfile_b64 = filebase64(
      "${path.module}/../../intern-task-app/Dockerfile"
    )

    app_b64 = filebase64(
      "${path.module}/../../intern-task-app/app/app.py"
    )
  })

  # Do not recreate the server when its startup script changes
  lifecycle {
    ignore_changes = [user_data]
  }

  # Ensure public routing is ready before the server starts
  depends_on = [
    aws_route_table_association.public
  ]

  tags = {
    Name = "intern-task-ec2"
  }
}