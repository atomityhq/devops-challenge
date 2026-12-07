
resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.app.id]

  user_data = templatefile("${path.module}/templates/cloud-init.yaml.tftpl", {
    app_port          = local.app_port
    dockerfile_base64 = local.dockerfile_base64
    app_source_base64 = local.app_source_base64
  })

  lifecycle {
    ignore_changes = [user_data]
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 20
    encrypted   = true
  }

  depends_on = [
    aws_route_table_association.public,
    aws_vpc_security_group_ingress_rule.app,
    aws_vpc_security_group_egress_rule.http,
    aws_vpc_security_group_egress_rule.https
  ]

  tags = merge(local.common_tags, {
    Name = "${local.project_name}-ec2"
  })
}
