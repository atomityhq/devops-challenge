output "public_ip" {
  description = "EC2 instance public IPv4 address."
  value       = aws_instance.app.public_ip
}

output "app_port" {
  description = "Port the container listens on, taken from the app Dockerfile."
  value       = local.app_port
}
