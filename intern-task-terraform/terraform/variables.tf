variable "aws_region" {
  description = "AWS region used for the example infrastructure."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Plausible Amazon Linux 2023 x86_64 AMI ID for us-east-1; override when launching in another region."
  type        = string
  default     = "ami-063d43db0594b521b"
}

variable "instance_type" {
  description = "EC2 instance size."
  type        = string
  default     = "t3.micro"
}

variable "ssh_cidr" {
  description = "Single trusted IPv4 CIDR allowed to connect to SSH, typically your public IP with /32."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && var.ssh_cidr != "0.0.0.0/0"
    error_message = "ssh_cidr must be a specific IPv4 CIDR (not 0.0.0.0/0), for example 203.0.113.10/32."
  }
}
