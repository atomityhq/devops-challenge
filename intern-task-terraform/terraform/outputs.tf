# Output the public IP of the instance
output "public_ip" {
  description = "Public IP of the instance"
  value       = aws_instance.app.public_ip
}

# Output the public DNS of the instance
output "app_port" {
  description = "Port intern-task-app listens on (read from its Dockerfile)"
  value       = local.app_port
}
