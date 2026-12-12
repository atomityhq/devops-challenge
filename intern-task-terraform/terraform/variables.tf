variable "aws_region" {
  description = "AWS region for the challenge"
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu Linux AMI ID for offline planning"
  type        = string
  default     = "ami-0c7217cdde317cfec"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "instance_name" {
  description = "EC2 instance name"
  type        = string
  default     = "intern-task-app"
}

variable "ssh_cidr" {
  description = "Trusted IPv4 CIDR for SSH access"
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.ssh_cidr)) &&
      try(tonumber(split("/", var.ssh_cidr)[1]) > 0, false)
    )
    error_message = "Provide a valid IPv4 CIDR other than 0.0.0.0/0."
  }
}

locals {
  app_port = 5000
}