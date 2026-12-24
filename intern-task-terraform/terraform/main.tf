

locals {
  bootstrap_user_data = templatefile(
    "${path.module}/user_data.sh.tftpl",
    {
      admin_username = var.admin_username
      app_port       = var.app_port

      dockerfile_base64 = filebase64(
        "${path.module}/../../intern-task-app/Dockerfile"
      )

      app_source_base64 = filebase64(
        "${path.module}/../../intern-task-app/app/app.py"
      )
    }
  )
}

# EC2 instance for the application
resource "aws_instance" "app" {
  ami           = var.ami_id
  instance_type = var.instance_type

  # Networking configuration
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true

  # Temporary bootstrap configuration
  # Replaced with the cloud-init template in Step 19
  user_data = local.bootstrap_user_data

  user_data_replace_on_change = false

  # Encrypted root storage
  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true
  }

  # Require Instance Metadata Service Version 2
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  # Prevent user_data changes from affecting an existing instance
  lifecycle {
    ignore_changes = [user_data]
  }

  # Ensure public routing is ready before instance creation
  depends_on = [
    aws_route_table_association.public
  ]

  tags = {
    Name = "${var.project_name}-ec2"
  }
}
