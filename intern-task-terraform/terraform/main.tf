locals {
  app_port = 8080
}

resource "aws_instance" "app" {
  ami           = var.ami_id
  instance_type = var.instance_type

  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.instance.id]
  associate_public_ip_address = true

  # Embed the actual Task 1 Dockerfile and application source.
  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    dockerfile_b64 = filebase64("${path.module}/../../intern-task-app/Dockerfile")
    app_py_b64     = filebase64("${path.module}/../../intern-task-app/app/app.py")
    app_port       = local.app_port
  })

  # Updating user_data must not destroy and recreate the instance.
  user_data_replace_on_change = false

  # Ensure internet routing exists before the instance boots.
  depends_on = [
    aws_route_table_association.public
  ]

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "intern-task-app-instance"
  }
}
