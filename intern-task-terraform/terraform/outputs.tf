output "instance_public_ip" {
  description = "Public IP of the app instance."
  value       = aws_instance.app.public_ip
}

output "app_port" {
  description = "Port the app listens on (the only port besides SSH the security group allows in)."
  value       = var.app_port
}

output "app_url" {
  description = "Convenience URL for the running app."
  value       = "http://${aws_instance.app.public_ip}:${var.app_port}/"
}

output "instance_id" {
  description = "Instance id, handy for `aws ec2 get-console-output` when debugging user_data."
  value       = aws_instance.app.id
}

output "vpc_id" {
  description = "VPC id."
  value       = aws_vpc.this.id
}

output "public_subnet_id" {
  description = "Id of the public subnet the instance sits in."
  value       = aws_subnet.public.id
}

output "security_group_id" {
  description = "Id of the instance security group."
  value       = aws_security_group.app.id
}
