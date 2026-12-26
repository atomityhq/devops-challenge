resource "aws_security_group" "app" {
  name        = "${local.name}-sg"
  description = "Network access for the application instance"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "${local.name}-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.app.id

  description = "SSH from trusted network"
  cidr_ipv4   = var.ssh_cidr
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app" {
  security_group_id = aws_security_group.app.id

  description = "Public access to the application"
  cidr_ipv4   = "0.0.0.0/0"
  from_port   = local.app_port
  to_port     = local.app_port
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "web" {
  for_each = toset(["80", "443"])

  security_group_id = aws_security_group.app.id

  description = "Outbound web traffic for package and image downloads"
  cidr_ipv4   = "0.0.0.0/0"
  from_port   = tonumber(each.value)
  to_port     = tonumber(each.value)
  ip_protocol = "tcp"
}
