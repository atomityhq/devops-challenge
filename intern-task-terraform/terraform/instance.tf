resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app.id]

  metadata_options {
    http_tokens = "required" # IMDSv2 only
  }

  root_block_device {
    encrypted = true
  }

  # The bootstrap downloads packages at first boot, so the internet route must exist
  # before the instance starts. Nothing in the arguments above implies that ordering.
  depends_on = [aws_route.internet, aws_route_table_association.public]

  tags = { Name = "intern-task-app" }
}
