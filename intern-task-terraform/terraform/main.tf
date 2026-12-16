locals {
  app_dir    = "${path.module}/../../intern-task-app"
  dockerfile = file("${local.app_dir}/Dockerfile")

  # The Dockerfile is the single source of truth for the port.
  app_port = tonumber(regex("(?m)^EXPOSE\\s+(\\d+)", local.dockerfile)[0])
}

resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app.id]

  user_data = templatefile("${path.module}/user_data.yaml.tftpl", {
    admin_username = var.admin_username
    app_port       = local.app_port
    dockerfile_b64 = base64encode(local.dockerfile)
    app_py_b64     = filebase64("${local.app_dir}/app/app.py")
  })

  # cloud-init only reads user_data on first boot, so changing it on a running
  # instance does nothing useful. Roll out a new one with -replace instead.
  lifecycle {
    ignore_changes = [user_data]
  }

  # First boot downloads packages, so the route out has to exist by then.
  depends_on = [aws_route_table_association.public]

  tags = { Name = "intern-task-app" }
}
