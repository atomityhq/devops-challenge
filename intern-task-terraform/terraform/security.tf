resource "aws_security_group" "app" {
  name        = "${var.project_name}-sg"
  description = "Security group for the internship application"
  vpc_id      = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.app.id

  description = "SSH from trusted network"
  cidr_ipv4   = var.ssh_cidr
  ip_protocol = "tcp"
  from_port   = 22
  to_port     = 22
}

resource "aws_vpc_security_group_ingress_rule" "application" {
  security_group_id = aws_security_group.app.id

  description = "Public application access"
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port   = local.app_port
  to_port     = local.app_port
}

resource "aws_vpc_security_group_egress_rule" "outbound" {
  security_group_id = aws_security_group.app.id

  description = "Outbound access for package and image downloads"
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}