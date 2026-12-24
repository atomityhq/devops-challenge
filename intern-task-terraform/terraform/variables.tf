variable "environment" {
  type    = string
  default = "prod"
}
variable "region" {
  type    = string
  default = "us-east-1"
}
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}
variable "subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
# Placeholder: use a real Ubuntu 24.04 amd64 AMI before any real apply
variable "ami_id" {
  type    = string
  default = "ami-0123456789abcdef0"
}

# Pass at run time with -var
variable "ssh_public_key" { type = string }
variable "ssh_cidr" {
  type        = string
  nullable    = false
  description = "The one CIDR allowed to SSH, /24 to /32"
}
