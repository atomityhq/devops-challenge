locals {
  app_dir = "${path.module}/../../intern-task-app"

  # The real files from the other task, not copies. Line endings are normalized
  # so Windows and Linux checkouts produce the same user_data.
  dockerfile = replace(file("${local.app_dir}/Dockerfile"), "\r\n", "\n")
  app_source = replace(file("${local.app_dir}/app/app.py"), "\r\n", "\n")

  # Read from the Dockerfile so the port can't drift from the image.
  app_port = tonumber(regex("(?m)^ENV PORT=(\\d+)$", local.dockerfile)[0])

  user_data = templatefile("${path.module}/user_data.yaml.tftpl", {
    admin_user     = var.admin_user
    ssh_public_key = var.ssh_public_key
    ssh_cidr       = var.ssh_cidr
    app_port       = local.app_port
    dockerfile_b64 = base64encode(local.dockerfile)
    app_source_b64 = base64encode(local.app_source)
  })
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true
  user_data                   = local.user_data

  # IMDSv2 only.
  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  tags = { Name = var.name }

  # First boot needs the internet, and nothing above refers to the route.
  depends_on = [
    aws_route.internet,
    aws_route_table_association.public,
    aws_vpc_security_group_egress_rule.web,
  ]

  lifecycle {
    # cloud-init runs user_data only on first boot, so pushing a new version to
    # an existing instance would restart or replace it for nothing.
    # To roll out a change: terraform apply -replace=aws_instance.app
    ignore_changes = [user_data]
  }
}