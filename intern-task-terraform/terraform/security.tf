resource "aws_security_group" "app" {
  name        = "intern-task-security-group"
  description = "Allow restricted SSH and public application traffic"
  vpc_id      = aws_vpc.main.id

  # Allow SSH only from the supplied CIDR
  ingress {
    description = "Restricted SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  # Allow users to access our Python application
  ingress {
    description = "Public application access"
    from_port   = local.app_port
    to_port     = local.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow the server to download packages and Docker images
  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "intern-task-security-group"
  }
}