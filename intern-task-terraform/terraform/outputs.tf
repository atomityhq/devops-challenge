output "public_ip" {
  description = "Public IP of the app instance."
  value       = aws_instance.app.public_ip
}

output "app_port" {
  description = "Port intern-task-app listens on."
  value       = local.app_port
}

output "app_url" {
  description = "Convenience URL for the app."
  value       = "http://${aws_instance.app.public_ip}:${local.app_port}/"
}
