# The instance needs outbound access at first boot
output "id" {
  value      = aws_security_group.this.id
  depends_on = [aws_vpc_security_group_egress_rule.web]
}
