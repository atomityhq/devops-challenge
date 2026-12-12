variable "aws_region" {
  description = "AWS region for infrastructure deployment."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name prefix for infrastructure resources."
  type        = string
  default     = "intern-task"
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

variable "ami_id" {
  description = "Ubuntu AMI ID used for the EC2 instance."
  type        = string
  default     = "ami-0c7217cdde317cfec"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "ssh_cidr" {
  description = "Trusted IPv4 CIDR permitted to access SSH."
  type        = string
  nullable    = false

  validation {
    condition = (
      can(cidrnetmask(var.ssh_cidr)) &&
      try(tonumber(split("/", var.ssh_cidr)[1]) > 0, false)
    )

    error_message = "Provide a valid restricted IPv4 CIDR. SSH access from the entire internet is not permitted."
  }
}