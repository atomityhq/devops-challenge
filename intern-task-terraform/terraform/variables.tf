variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "ssh_cidr" {
  description = "The one CIDR allowed to reach port 22, e.g. 203.0.113.7/32. No default: there is no sane guess for your IP."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && !endswith(var.ssh_cidr, "/0")
    error_message = "ssh_cidr must be a valid IPv4 CIDR and must not be open to the whole internet."
  }
}

variable "ami_id" {
  description = "Ubuntu 24.04 x86_64 AMI. user_data relies on apt, ufw and cloud-init."
  type        = string
  default     = "ami-0e2c8caa4b6378d8c"
}

variable "instance_type" {
  description = "EC2 instance type; must match the AMI architecture."
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "admin_username" {
  description = "Non-root user created on the instance with passwordless sudo."
  type        = string
  default     = "appadmin"
}
