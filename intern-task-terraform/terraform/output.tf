
output "instance_public_ip" {
  description = "public IP of app ec2"
  value       = aws_instance.ec2.public_ip
}

output "app_port" {
  description = "app listening on port X"
  value       = var.app_port
}
