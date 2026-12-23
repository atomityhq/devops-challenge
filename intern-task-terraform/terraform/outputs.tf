output "ec2_public_ip" {
  description = "Public IPv4 address of the application server"
  value       = aws_instance.app.public_ip
}

output "app_port" {
  description = "Port used by the application"
  value       = var.app_port
}
