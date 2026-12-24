
# Security group for the application EC2 instance
resource "aws_security_group" "app" {
  name        = "${var.project_name}-sg"
  description = "Security group for the intern task application"
  vpc_id      = aws_vpc.main.id

  # Allow SSH only from an authorized network
  ingress {
    description = "Restricted SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_allowed_cidr]
  }

  # Allow public access to the application
  ingress {
    description = "Public application access"
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow outbound traffic for packages and Docker images
  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg"
  }
}
