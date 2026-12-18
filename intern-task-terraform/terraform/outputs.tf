
output "instance_public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.app.public_ip
}

output "application_port" {
  description = "Application listening port"
  value       = var.app_port
}
