output "public_ip" { value = aws_instance.this.public_ip }
output "user_data_sha" { value = sha256(aws_instance.this.user_data) }
