locals {
  app_directory = "${path.module}/../../intern-task-app"

  dockerfile = file("${local.app_directory}/Dockerfile")

  app_port = tonumber(
    regex("(?m)^EXPOSE\\s+([0-9]+)", local.dockerfile)[0]
  )
}

resource "aws_instance" "app" {
  ami           = var.ami_id
  instance_type = var.instance_type

  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true

  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    app_port       = local.app_port
    dockerfile_b64 = filebase64("${local.app_directory}/Dockerfile")
    app_source_b64 = filebase64("${local.app_directory}/app/app.py")
  })

  user_data_replace_on_change = false

  lifecycle {
    ignore_changes = [user_data]
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size = 10
    volume_type = "gp3"
    encrypted   = true
  }

  depends_on = [
    aws_route_table_association.public
  ]

  tags = {
    Name = var.project_name
  }
}