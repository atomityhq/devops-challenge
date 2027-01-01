output "instance-public-ip" {
  description = "Instance Public IP"
  value       = aws_instance.intern-task-app.public_ip
}

output "application_port" {
  description = "Application port"
  value       = 5000
}