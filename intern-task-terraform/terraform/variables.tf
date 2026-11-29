
variable "aws_region" {
  description = "AWS region where the infrastructure would be deployed."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Plan-only placeholder. Override with a valid Amazon Linux 2023 x86_64 AMI ID before deployment."
  type        = string
  default     = "ami-0abcdef1234567890"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "ssh_cidr" {
  description = "CIDR range allowed to access the instance over SSH. Supply your public IP with /32."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_cidr, 0))
    error_message = "ssh_cidr must be a valid IPv4 CIDR block, for example 203.0.113.10/32."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the public subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "app_port" {
  description = "Port on which the intern-task-app listens."
  type        = number
  default     = 5000
}
