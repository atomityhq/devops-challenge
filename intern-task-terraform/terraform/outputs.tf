output "public_ip" { value = module.ec2.public_ip }
output "app_port" { value = local.app_port }
output "user_data_sha" { value = module.ec2.user_data_sha }
