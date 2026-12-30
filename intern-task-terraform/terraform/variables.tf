variable "ssh_cidr" {
  description = "IPv4 CIDR allowed to SSH in, e.g. 203.0.113.7/32. Also written to the host firewall at first boot, so changing it later requires replacing the instance."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && !endswith(var.ssh_cidr, "/0")
    error_message = "ssh_cidr must be a valid IPv4 CIDR and must not be open to the whole internet (/0)."
  }
}

variable "ssh_public_key" {
  description = "Public key authorized for admin_user. If null, nobody can log in over SSH."
  type        = string
  default     = null
}

variable "admin_user" {
  description = "Non-root user with passwordless sudo, created at first boot."
  type        = string
  default     = "deploy"
}

variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu 24.04 x86_64 AMI. The default is a placeholder. user_data relies on apt and ufw, so a real value must be Ubuntu."
  type        = string
  default     = "ami-0123456789abcdef0"
}

variable "instance_type" {
  description = "EC2 instance type (x86_64, to match the AMI)."
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "name" {
  description = "Name tag for the resources."
  type        = string
  default     = "intern-task"
}