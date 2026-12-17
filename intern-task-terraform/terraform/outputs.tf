
output "instance_public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.app.public_ip
}

output "app_port" {
  description = "Port on which the application listens"
  value       = local.app_port
}
