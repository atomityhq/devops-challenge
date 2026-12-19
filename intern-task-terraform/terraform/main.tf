
resource "aws_instance" "ec2" {
  ami           = var.ami_id
  instance_type = var.instance_type

  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app.id]

  user_data_base64 = data.cloudinit_config.config.rendered

  associate_public_ip_address = true
  user_data_replace_on_change = false

  tags = {
    Name = "app-ec2"
  }
}

data "cloudinit_config" "config" {
  gzip          = true
  base64_encode = true
  part {
    content_type = "text/cloud-config"
    content = templatefile("${path.module}/cloud-init.yaml", {
      app_port : var.app_port
    })
  }
}

