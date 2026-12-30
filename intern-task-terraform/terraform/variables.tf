variable "aws_region" {
  description = "AWS region. ami_id must exist in this region."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC. The public subnet is carved out of it."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrsubnet(var.vpc_cidr, 8, 0))
    error_message = "vpc_cidr must be an IPv4 CIDR block with room for a subnet 8 bits smaller, such as 10.0.0.0/16."
  }
}

# No default on purpose: a guess would either lock you out or let others in.
variable "ssh_allowed_cidr" {
  description = "IPv4 CIDR allowed to reach SSH, such as 203.0.113.10/32."
  type        = string
  nullable    = false

  validation {
    condition     = can(cidrnetmask(var.ssh_allowed_cidr)) && try(tonumber(split("/", var.ssh_allowed_cidr)[1]) >= 16, false)
    error_message = "ssh_allowed_cidr must be an IPv4 CIDR of /16 or narrower. 0.0.0.0/0 is not accepted."
  }
}

variable "ami_id" {
  description = "Ubuntu 24.04 AMI for the instance. Pinned, because a lookup of the latest image would replace the instance on every new release."
  type        = string
  default     = "ami-0bc61800db4b2b4d5" # Ubuntu 24.04 amd64, 20261218, us-east-1
}

variable "instance_type" {
  description = "EC2 instance type. Its architecture must match the AMI."
  type        = string
  default     = "t3.micro"
}

variable "admin_user" {
  description = "Non-root user with passwordless sudo, created at first boot."
  type        = string
  default     = "deploy"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,31}$", var.admin_user))
    error_message = "admin_user must be a lowercase Linux user name."
  }
}

variable "ssh_public_key" {
  description = "Optional public key for admin_user. Setting it also opens SSH in the host firewall, for ssh_allowed_cidr only. Read at first boot."
  type        = string
  default     = null
}
