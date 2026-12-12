resource "aws_instance" "app" {
  ami           = var.ami_id
  instance_type = var.instance_type

  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true

  user_data = replace(
    templatefile(
      "${path.module}/templates/user-data.sh.tftpl",
      {
        dockerfile_base64 = base64encode(local.dockerfile)
        app_source_base64 = base64encode(local.app_source)
        app_port          = local.app_port
      }
    ),
    "\r\n",
    "\n"
  )

  user_data_replace_on_change = false

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 10
    encrypted             = true
    delete_on_termination = true
  }

  depends_on = [
    aws_route_table_association.public,
    aws_vpc_security_group_egress_rule.outbound,
    aws_vpc_security_group_ingress_rule.application
  ]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-instance"
  })
}