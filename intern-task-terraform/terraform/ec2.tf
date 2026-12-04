resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true
  key_name                    = var.key_name

  user_data_base64 = base64gzip(templatefile(
    "${path.module}/templates/user_data.yaml.tftpl",
    {
      app_port         = local.app_port
      ssh_allowed_cidr = var.ssh_allowed_cidr
      app_files        = local.app_context_files
    }
  ))

  lifecycle {
    ignore_changes = [user_data_base64]
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    name = "${var.project_name}-ec2"
  }
}
