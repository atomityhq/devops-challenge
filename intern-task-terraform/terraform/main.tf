locals {
  name    = "intern-task-app"
  app_dir = "${path.module}/../../intern-task-app"

  # The real build context from the other task, embedded in user_data.
  # Line endings are normalised so Windows and Linux checkouts plan the same.
  app_files = {
    for f in ["Dockerfile", ".dockerignore", "app/app.py"] :
    f => replace(file("${local.app_dir}/${f}"), "\r\n", "\n")
  }

  # The Dockerfile is the single source of truth for the port. If this line
  # disappears from it, the plan fails instead of opening the wrong port.
  app_port = tonumber(regex("(?m)^ENV\\s+PORT=(\\d+)", local.app_files["Dockerfile"])[0])

  user_data = replace(templatefile("${path.module}/templates/cloud-init.yaml.tftpl", {
    admin_username       = var.admin_username
    admin_ssh_public_key = var.admin_ssh_public_key
    ssh_allowed_cidr     = var.ssh_allowed_cidr
    app_name             = local.name
    app_port             = local.app_port
    app_files            = local.app_files
  }), "\r\n", "\n")
}

resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app.id]
  user_data              = local.user_data

  metadata_options {
    http_tokens = "required" # IMDSv2 only
  }

  root_block_device {
    volume_size = 20 # GiB; the AMI default is tight for Docker builds
    encrypted   = true
  }

  tags = { Name = local.name }

  lifecycle {
    # cloud-init only runs user_data at first boot, so pushing a change to an
    # existing instance achieves nothing but a replacement or a stop/start.
    # To roll out a new bootstrap on purpose:
    #   terraform apply -replace=aws_instance.app
    ignore_changes = [user_data]
  }

  # cloud-init downloads packages as soon as the instance boots, so its route
  # to the internet has to exist first. Nothing above implies that ordering.
  depends_on = [
    aws_route_table_association.public,
    aws_vpc_security_group_egress_rule.web,
  ]
}
