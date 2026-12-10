variable "aws_region" {
  description = "AWS region to plan against."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "AMI for the instance. Placeholder: this config is only ever planned, never launched."
  type        = string
  default     = "ami-0e2c8caa4b6378d8c"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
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

variable "app_port" {
  description = "Port the app listens on. Must match PORT and EXPOSE in intern-task-app/Dockerfile."
  type        = number
  default     = 5000
}

variable "admin_user" {
  description = "Non-root user created on the instance, with passwordless sudo."
  type        = string
  default     = "deploy"
}

variable "ssh_allowed_cidr" {
  description = "The one CIDR block allowed to SSH to the instance, e.g. your own IP as 203.0.113.7/32."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_allowed_cidr)) && var.ssh_allowed_cidr != "0.0.0.0/0"
    error_message = "ssh_allowed_cidr must be a valid CIDR block and must not be 0.0.0.0/0."
  }
}

variable "ssh_public_key" {
  description = "Public SSH key for the admin user. Leave empty to create the user without a key."
  type        = string
  default     = ""
}
