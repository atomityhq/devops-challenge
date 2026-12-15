resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true

  user_data = templatefile("${path.module}/templates/user_data.sh.tftpl", {
    dockerfile_b64 = filebase64("${path.module}/../../intern-task-app/Dockerfile")
    app_py_b64     = filebase64("${path.module}/../../intern-task-app/app/app.py")
    app_port       = var.app_port
  })

  user_data_replace_on_change = false

  lifecycle {
    ignore_changes = [user_data]
  }

  tags = {
    Name        = "intern-task-app-ec2"
    Environment = var.environment_tag
  }
}