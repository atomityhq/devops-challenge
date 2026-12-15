variable "aws_region" {
  description = "AWS region where resources will be provisioned."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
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

variable "ssh_allowed_cidr" {
  description = "Specific CIDR block permitted to connect via SSH (must not be 0.0.0.0/0)."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0)) && var.ssh_allowed_cidr != "0.0.0.0/0"
    error_message = "ssh_allowed_cidr must be a valid IPv4 CIDR block and cannot be open to the world (0.0.0.0/0)."
  }
}

variable "app_port" {
  description = "Port exposed by intern-task-app's Dockerfile."
  type        = number
  default     = 5000
}

variable "environment_tag" {
  description = "Environment tag applied to infrastructure resources (used to verify non-replacement on unrelated changes)."
  type        = string
  default     = "dev"
}