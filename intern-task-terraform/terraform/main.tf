locals {
  app_dir    = "${path.module}/../../intern-task-app"
  dockerfile = file("${local.app_dir}/Dockerfile")
  app_py     = file("${local.app_dir}/app/app.py")

  app_port = 8080
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true

  user_data = templatefile("${path.module}/cloud-init.yaml.tftpl", {
    admin_user     = var.admin_user
    ssh_public_key = var.ssh_public_key
    app_port       = local.app_port
    dockerfile_b64 = base64encode(local.dockerfile)
    app_py_b64     = base64encode(local.app_py)
  })

  lifecycle {
    ignore_changes = [user_data]

    precondition {
      condition     = strcontains(local.dockerfile, "PORT=${local.app_port}")
      error_message = "local.app_port does not match the PORT in intern-task-app/Dockerfile."
    }
  }

  tags = {
    Name = "${var.name}-app"
  }
}
