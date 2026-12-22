variable "region" {
  description = "AWS region to use"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "ssh_cidr" {
  description = "CIDR allowed to SSH to the instance (for example, your IP as x.x.x.x/32)"
  type        = string
}

variable "app_port" {
  description = "Port the app listens on (must match the Dockerfile)"
  type        = number
  default     = 8080
}

variable "ami_id" {
  description = "AMI to launch (never actually launched, so any plausible ID works)"
  type        = string
  default     = "ami-0abcdef1234567890"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}