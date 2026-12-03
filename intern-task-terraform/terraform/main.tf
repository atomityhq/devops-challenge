locals {
  user_data = templatefile("${path.module}/user_data.yaml.tftpl", {
    app_port            = var.app_port
    ssh_cidr            = var.ssh_cidr
    admin_username      = var.admin_username
    ssh_authorized_keys = jsonencode(compact([var.ssh_public_key]))
    # Embed the REAL Dockerfile and app source from the other task
    dockerfile_b64 = base64encode(file("${path.module}/../../intern-task-app/Dockerfile"))
    app_py_b64     = base64encode(file("${path.module}/../../intern-task-app/app/app.py"))
  })
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true
  user_data                   = local.user_data

  metadata_options {
    http_tokens = "required" # IMDSv2 only
  }

  root_block_device {
    encrypted = true
  }

  tags = {
    Name = "atomity-app"
  }

  lifecycle {
    # cloud-init runs only on first boot, so a user_data change can never
    # re-run on a live instance. Ignore it so plan stays clean.
    ignore_changes = [user_data]
  }
}
