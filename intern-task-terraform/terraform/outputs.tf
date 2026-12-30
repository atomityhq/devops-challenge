output "public_ip" {
  description = "Public IP address of the instance."
  value       = aws_instance.app.public_ip
}

output "app_port" {
  description = "Port the app listens on, taken from its Dockerfile."
  value       = local.app_port
}
