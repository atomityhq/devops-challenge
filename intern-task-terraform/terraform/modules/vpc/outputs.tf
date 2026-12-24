output "vpc_id" { value = aws_vpc.this.id }

# The instance needs a working route at first boot
output "subnet_id" {
  value      = aws_subnet.public.id
  depends_on = [aws_route_table_association.public, aws_network_acl.public]
}
