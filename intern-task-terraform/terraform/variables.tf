variable "aws_region" {
  description = "AWS region used by the provider"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name used for resource names and tags"
  type        = string
  default     = "intern-task-app"
}

variable "ami_id" {
  description = "Ubuntu 24.04 x86_64 AMI example for us-east-1"
  type        = string
  default     = "ami-09ad793fcb52676db"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR range for the VPC"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "public_subnet_cidr" {
  description = "IPv4 CIDR range for the public subnet"
  type        = string
  default     = "10.0.1.0/24"

  validation {
    condition     = can(cidrnetmask(var.public_subnet_cidr))
    error_message = "public_subnet_cidr must be a valid IPv4 CIDR block."
  }
}

variable "ssh_allowed_cidr" {
  description = "Trusted IPv4 CIDR allowed to connect over SSH"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_allowed_cidr)) && var.ssh_allowed_cidr != "0.0.0.0/0"
    error_message = "ssh_allowed_cidr must be a valid IPv4 CIDR and cannot be 0.0.0.0/0."
  }
}

variable "key_name" {
  description = "Optional existing EC2 key pair name"
  type        = string
  default     = null
}
