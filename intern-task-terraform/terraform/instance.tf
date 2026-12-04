locals {
  user_data = templatefile("${path.module}/templates/cloud-init.yaml.tftpl", {
    app_port         = local.app_port
    ssh_cidr         = var.ssh_cidr
    ssh_public_key   = var.ssh_public_key
    dockerfile_b64   = filebase64("${local.app_dir}/Dockerfile")
    dockerignore_b64 = filebase64("${local.app_dir}/.dockerignore")
    app_py_b64       = filebase64("${local.app_dir}/app/app.py")
  })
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
    encrypted = true
  }

  # The bootstrap downloads packages at first boot, so the internet route must exist
  # before the instance starts. Nothing in the arguments above implies that ordering.
  depends_on = [aws_route.internet, aws_route_table_association.public]

  tags = { Name = "intern-task-app" }
}
