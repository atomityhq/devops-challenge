output "public_ip" {
  description = "Public IPv4 address of the instance."
  value       = aws_instance.app.public_ip
}

output "app_port" {
  description = "App's TCP port, read from the Dockerfile."
  value       = local.app_port
}
