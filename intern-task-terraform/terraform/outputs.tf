output "public_ip" {
  description = "Public IPv4 address of the application instance."
  value       = aws_instance.app.public_ip
}

output "app_port" {
  description = "Application listen port, shared by Docker, security group and firewall."
  value       = local.app_port
}
