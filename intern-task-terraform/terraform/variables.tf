variable "aws_region" {
  description = "AWS region where the infrastructure will be created."
  type        = string
  default     = "us-east-1"
}

variable "ssh_allowed_cidr" {
  description = "CIDR range allowed to connect through SSH."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "The SSH allowed CIDR must be a valid IPv4 CIDR range."
  }
}

variable "ami_id" {
  description = "Ubuntu AMI ID for the EC2 instance."
  type        = string
  default     = "ami-0e86e20dae9224db8"
}