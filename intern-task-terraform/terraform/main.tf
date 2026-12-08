resource "aws_instance" "app" {
  ami           = var.ami_id
  instance_type = var.instance_type

  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app.id]

  associate_public_ip_address = true

  user_data_replace_on_change = false


  user_data = templatefile("${path.module}/cloud-init.yaml", {
    ssh_allowed_cidr = var.ssh_allowed_cidr
    app_port         = var.app_port
  })

  tags = {
    Name = "intern-task-app"
  }
}
