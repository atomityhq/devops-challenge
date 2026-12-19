# Display the public IP address of our server
output "instance_public_ip" {
  description = "Public IPv4 address of the EC2 instance"
  value       = aws_instance.app.public_ip
}

# Display the application's port
output "app_port" {
  description = "Port used by the Python application"
  value       = local.app_port
}