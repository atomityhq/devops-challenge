resource "aws_instance" "this" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]

  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    app_port       = var.app_port
    ssh_cidrs      = var.ssh_cidrs
    ssh_key_b64    = base64encode(var.ssh_public_key)
    dockerfile_b64 = base64encode(var.dockerfile)
    app_b64        = base64encode(var.app_source)
  })

  # IMDSv2 only; user_data also blocks the app user
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 16
    encrypted   = true
  }

  tags = { Name = var.name }

  # cloud-init runs once, so later script changes must not touch the server
  lifecycle {
    ignore_changes = [user_data]
  }
}
