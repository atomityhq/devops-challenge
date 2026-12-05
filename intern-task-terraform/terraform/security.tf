resource "aws_security_group" "app" {
  name        = "intern-task-app"
  description = "SSH from one CIDR, the app port from anywhere"
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "intern-task-app" }
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.app.id
  description       = "SSH from the one allowed CIDR"
  cidr_ipv4         = var.ssh_cidr
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "app" {
  security_group_id = aws_security_group.app.id
  description       = "The app port, from anywhere"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = local.app_port
  to_port           = local.app_port
}

# Terraform removes AWS's default allow-all egress rule from a security group it manages.
# The bootstrap needs outbound access (apt, Docker's package repo, the base image pull),
# so egress is opened explicitly. The README's "nothing else" is about inbound traffic.
resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.app.id
  description       = "Outbound for the bootstrap: packages and the base image"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
