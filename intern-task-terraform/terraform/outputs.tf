output "app_port" {
  description = "The port the app listens on, read from intern-task-app's Dockerfile."
  value       = local.app_port
}

output "public_ip" {
  description = "The instance's public IP. It changes if the instance is stopped and started."
  value       = aws_instance.app.public_ip
}

output "instance_id" {
  description = "The EC2 instance ID."
  value       = aws_instance.app.id
}
