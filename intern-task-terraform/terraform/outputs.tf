output "instance_public_ip" {
  description = "Public IPv4 address of the provisioned EC2 instance."
  value       = aws_instance.app.public_ip
}

output "app_port" {
  description = "Port on which intern-task-app is listening."
  value       = var.app_port
}