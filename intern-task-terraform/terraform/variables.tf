variable "aws_region" {
  description = "AWS region for the infrastructure"
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu AMI ID for the EC2 instance"
  type        = string
  default     = "ami-0c7217cdde317cfec"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "IPv4 CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "ssh_cidr" {
  description = "Trusted IPv4 CIDR permitted to access SSH"
  type        = string
  nullable    = false

  validation {
    condition = (
      can(cidrnetmask(var.ssh_cidr)) &&
      !endswith(var.ssh_cidr, "/0")
    )

    error_message = "Provide a valid IPv4 CIDR with a prefix greater than zero."
  }
}

locals {
  app_port = 5000
  name     = "intern-task-app"
}
