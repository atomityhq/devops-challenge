# Define the variables used in the Terraform configuration, including SSH CIDR, public key, AMI ID, instance type, region, admin user, VPC CIDR, and subnet CIDR.

variable "ssh_cidr" {
  description = "The one CIDR allowed to SSH in, e.g. 203.0.113.4/32. No default on purpose."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_cidr, 0)) && var.ssh_cidr != "0.0.0.0/0"
    error_message = "ssh_cidr must be a valid CIDR and must not be 0.0.0.0/0."
  }
}

variable "ssh_public_key" {
  description = "Public key installed for the admin user. Empty = no SSH login possible."
  type        = string
  default     = ""
}

variable "ami_id" {
  description = "Ubuntu 22.04 AMI (apt-based; user_data uses apt). Never launched in this task."
  type        = string
  default     = "ami-0c7217cdde317cfec"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "admin_user" {
  type    = string
  default = "deploy"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}
