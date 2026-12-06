variable "ssh_cidr" {
  description = "The one CIDR allowed to SSH."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_cidr, 0)) && !endswith(var.ssh_cidr, "/0")
    error_message = "ssh_cidr must be a valid IPv4 CIDR narrower than /0."
  }
}

variable "ssh_public_key" {
  description = "Public key authorized for admin_username. Leave null to create the user without SSH access."
  type        = string
  default     = null
}

variable "admin_username" {
  description = "Non-root user created on the instance, with passwordless sudo."
  type        = string
  default     = "deploy"
}

variable "name" {
  description = "Name prefix for all resources."
  type        = string
  default     = "intern-task"
}

variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu 24.04 LTS AMI."
  type        = string
  default     = "ami-0e2c8caa4b6378d8c" # Ubuntu 24.04 LTS, us-east-1
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet; must be inside vpc_cidr."
  type        = string
  default     = "10.0.1.0/24"
}
