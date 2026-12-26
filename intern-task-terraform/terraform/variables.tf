variable "region" {
  description = "AWS region where infrastructure will be provisioned."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "subnet_cidr" {
  description = "CIDR block for the public subnet."
  type        = string
  default     = "10.0.1.0/24"

  validation {
    condition     = can(cidrnetmask(var.subnet_cidr))
    error_message = "subnet_cidr must be a valid IPv4 CIDR block."
  }
}

variable "ami_id" {
  description = "Ubuntu AMI for us-east-1 (amd64). Override for other regions."
  type        = string
  default     = "ami-0bc61800db4b2b4d5"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "admin_user" {
  description = "Non-root administrative user created during instance bootstrap."
  type        = string
  default     = "deploy"
}

variable "ssh_public_key" {
  description = "Optional SSH public key for the administrative user."
  type        = string
  default     = null
  nullable    = true
}

variable "ssh_allowed_cidr" {
  description = "Single IPv4 address allowed to connect through SSH, using /32."
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.ssh_allowed_cidr)) &&
      can(regex("/32$", var.ssh_allowed_cidr))
    )
    error_message = "Provide one valid IPv4 address using /32, for example 203.0.113.10/32."
  }
}


variable "project_name" {
  description = "Prefix used to name AWS resources."
  type        = string
  default     = "intern-task"
}