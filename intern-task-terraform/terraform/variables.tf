variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu 24.04 AMI. The user_data relies on apt and ufw."
  type        = string
  default     = "ami-0c7217cdde317cfec"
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

variable "subnet_cidr" {
  description = "CIDR block for the public subnet. Must sit inside vpc_cidr."
  type        = string
  default     = "10.0.1.0/24"
}

variable "ssh_cidr" {
  description = "The only IPv4 CIDR allowed to reach SSH, e.g. 203.0.113.7/32."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && !endswith(var.ssh_cidr, "/0")
    error_message = "ssh_cidr must be an IPv4 CIDR narrower than /0."
  }
}

variable "admin_username" {
  description = "Non-root user created on the instance, with passwordless sudo."
  type        = string
  default     = "appadmin"
}

variable "admin_ssh_public_key" {
  description = "Public key authorized for admin_username."
  type        = string
}
