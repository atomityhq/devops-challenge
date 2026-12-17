
variable "aws_region" {
  description = "AWS region where the infrastructure is configured."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu 24.04 AMI ID for the EC2 instance."
  type        = string
  default     = "ami-0e2c8caa4b6378d8c"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t2.micro"
}

variable "ssh_allowed_cidr" {
  description = "CIDR block permitted to access EC2 through SSH."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_allowed_cidr))
    error_message = "Provide a valid IPv4 CIDR block for SSH access."
  }
}

variable "app_port" {
  description = "Port on which the application listens."
  type        = number
  default     = 5000
}
