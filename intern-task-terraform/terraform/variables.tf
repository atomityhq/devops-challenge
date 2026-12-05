variable "aws_region" {
  description = "AWS region for the infrastructure."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name used to identify project resources."
  type        = string
  default     = "intern-task-app"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the public subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Example Ubuntu AMI ID for offline planning."
  type        = string
  default     = "ami-0c7217cdde317cfec"
}

variable "ssh_cidr" {
  description = "Specific IPv4 CIDR permitted for SSH."
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.ssh_cidr)) &&
      try(tonumber(split("/", var.ssh_cidr)[1]) > 0, false)
    )

    error_message = "Provide a valid restricted IPv4 CIDR, not an unrestricted /0 network."
  }
}