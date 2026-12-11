variable "aws_region" {
  description = "AWS region for infrastructure deployment"
  type        = string
  default     = "us-east-1"
}

variable "ssh_cidr" {
  description = "Trusted IPv4 CIDR allowed to access SSH"
  type        = string

  validation {
    condition = try(
      cidrnetmask(var.ssh_cidr) != "0.0.0.0",
      false
    )
    error_message = "SSH CIDR must be a valid IPv4 CIDR and must not allow the entire internet."
  }
}

variable "ami_id" {
  description = "Ubuntu AMD64 AMI ID for the selected AWS region"
  type        = string
  default     = "ami-04b70fa74e45c3917"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}
