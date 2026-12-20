output "public_ip" {
  description = "Public IP of the instance."
  value       = aws_instance.app.public_ip
}

output "app_port" {
  description = "Port the app listens on, read from intern-task-app's Dockerfile."
  value       = local.app_port
}

output "instance_id" {
  description = "Instance id. The no-replacement test compares it across runs."
  value       = aws_instance.app.id
}
