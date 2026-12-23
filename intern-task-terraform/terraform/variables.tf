variable "aws_region" {
  description = "AWS region for the infrastructure configuration"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name prefix used for project resources"
  type        = string
  default     = "intern-task"
}

variable "vpc_cidr" {
  description = "CIDR block for the project VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.20.1.0/24"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Amazon Linux 2 AMI ID for the selected region"
  type        = string
  default     = "ami-0c02fb55956c7d316"
}

variable "ssh_allowed_cidr" {
  description = "Single trusted IPv4 CIDR allowed to access SSH, for example 203.0.113.10/32"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_allowed_cidr)) && can(regex("/32$", var.ssh_allowed_cidr))
    error_message = "ssh_allowed_cidr must be one IPv4 address with a /32 prefix."
  }
}

variable "app_port" {
  description = "Port used by the application container"
  type        = number
  default     = 8080
}
