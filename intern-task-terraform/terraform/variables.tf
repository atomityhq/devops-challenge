variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu AMI for the instance (never launched in this task, any plausible ID works)."
  type        = string
  default     = "ami-0c7217cdde317cfec"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block of the public subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "ssh_cidr" {
  description = "The one CIDR allowed to SSH to the instance, e.g. 203.0.113.7/32. Required: there is no safe default."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_cidr, 0)) && var.ssh_cidr != "0.0.0.0/0"
    error_message = "ssh_cidr must be a valid CIDR and must not be 0.0.0.0/0."
  }
}

variable "ssh_public_key" {
  description = "Optional public key added to the non-root user so you can log in."
  type        = string
  default     = ""
}

variable "admin_user" {
  description = "Name of the non-root user created on the instance (passwordless sudo)."
  type        = string
  default     = "moheddine"
}
