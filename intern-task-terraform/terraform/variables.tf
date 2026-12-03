variable "aws_region" {
  description = "AWS region for the infrastructure"
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu 22.04 AMI ID (placeholder - the instance is never actually launched)"
  type        = string
  default     = "ami-0c02fb55956c7d316"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ssh_cidr" {
  description = "CIDR block allowed to access SSH (no default on purpose)"
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_cidr, 0))
    error_message = "ssh_cidr must be a valid CIDR block."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "app_port" {
  description = "Port the app listens on. Must match EXPOSE/PORT in intern-task-app/Dockerfile"
  type        = number
  default     = 8080
}

variable "admin_username" {
  description = "Non-root admin user created on the instance"
  type        = string
  default     = "deploy"
}

variable "ssh_public_key" {
  description = "Public SSH key for the admin user (optional)"
  type        = string
  default     = ""
}
