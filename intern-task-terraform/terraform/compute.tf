resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true

  user_data                   = local.cloud_init
  user_data_replace_on_change = false

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 10
    encrypted   = true
  }

  lifecycle {
    ignore_changes = [user_data]
  }

  depends_on = [
    aws_route_table_association.public,
    aws_vpc_security_group_egress_rule.http,
    aws_vpc_security_group_egress_rule.https
  ]

  tags = {
    Name = "intern-task-app"
  }
}
