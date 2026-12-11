resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app.id]

  user_data = templatefile("${path.module}/bootstrap.sh.tftpl", {
    app_port       = local.app_port
    dockerfile_b64 = filebase64("${path.module}/../../intern-task-app/Dockerfile")
    app_py_b64     = filebase64("${path.module}/../../intern-task-app/app/app.py")
  })

  user_data_replace_on_change = false

  depends_on = [
    aws_route_table_association.public,
    aws_vpc_security_group_egress_rule.outbound,
  ]

  tags = { Name = "intern-task-app" }
}