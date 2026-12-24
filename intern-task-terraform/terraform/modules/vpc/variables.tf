variable "name" { type = string }
variable "vpc_cidr" { type = string }
variable "subnet_cidr" { type = string }
variable "availability_zone" { type = string }
variable "app_port" { type = number }
variable "ssh_cidrs" { type = set(string) }
