
# EC2 instance ID
output "instance_id" {
  description = "ID of the application EC2 instance."
  value       = aws_instance.app.id
}

# EC2 public IPv4 address
output "public_ip" {
  description = "Public IPv4 address of the application EC2 instance."
  value       = aws_instance.app.public_ip
}

# Application listening port
output "application_port" {
  description = "TCP port on which the application listens."
  value       = var.app_port
}

# Application access URL
output "application_url" {
  description = "Public HTTP URL of the application."
  value       = "http://${aws_instance.app.public_ip}:${var.app_port}"
}
