variable "ssh_cidr" {
  description = "The only IPv4 CIDR allowed to reach SSH, e.g. 203.0.113.10/32. No default on purpose: there is no safe guess for \"my IP\"."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && !endswith(var.ssh_cidr, "/0")
    error_message = "ssh_cidr must be a valid IPv4 CIDR and must not be open to the whole internet (/0)."
  }
}

variable "admin_ssh_public_key" {
  description = "Public key for the admin user. When null, nobody can log in over SSH, so the host firewall keeps port 22 closed as well."
  type        = string
  default     = null
}

variable "admin_username" {
  description = "Non-root user with passwordless sudo, created on the instance."
  type        = string
  default     = "deploy"

  validation {
    condition     = can(regex("^[a-z_][a-z0-9_-]{0,31}$", var.admin_username)) && var.admin_username != "root"
    error_message = "admin_username must be a valid Linux user name other than root."
  }
}

variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu 24.04 LTS x86_64 AMI. user_data relies on apt and ufw. AMI IDs are regional, so change it together with region."
  type        = string
  default     = "ami-04b70fa74e45c3917"
}

variable "instance_type" {
  description = "EC2 instance type (x86_64, to match the default AMI)."
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC. The public subnet takes its first /24 (with the default /16)."
  type        = string
  default     = "10.0.0.0/16"
}
