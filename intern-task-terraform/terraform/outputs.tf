output "public_ip" {
  description = "Public IPv4 address of the EC2 instance."
  value       = aws_instance.app.public_ip
}

output "app_port" {
  description = "Port exposed by the internship application."
  value       = local.app_port
}
output "id" {
  description = "EC2 instance identifier."
  value       = aws_instance.app.id
}