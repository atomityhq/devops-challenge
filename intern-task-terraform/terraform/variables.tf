variable "ssh_allowed_cidr" {
  description = "The one IPv4 CIDR allowed to SSH to the instance, e.g. 203.0.113.7/32. No default: there is no sane guess for your IP."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_allowed_cidr)) && !endswith(var.ssh_allowed_cidr, "/0")
    error_message = "ssh_allowed_cidr must be a valid IPv4 CIDR and must not be open to the whole internet (/0)."
  }
}

variable "admin_ssh_public_key" {
  description = "SSH public key for the admin user. If null the user is still created, but nobody can log in over SSH."
  type        = string
  default     = null
}

variable "admin_username" {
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
  description = "Ubuntu AMI (the bootstrap uses apt and ufw). AMI IDs are region-specific, so override this along with region."
  type        = string
  default     = "ami-0c7217cdde317cfec"
}

variable "instance_type" {
  description = "EC2 instance type. Must match the AMI's architecture."
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet. Must be inside vpc_cidr."
  type        = string
  default     = "10.0.1.0/24"
}
