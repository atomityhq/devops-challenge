variable "aws_region" {
  description = "AWS region. The default AMI below is from us-east-1."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Prefix used in the Name tag of every resource."
  type        = string
  default     = "intern-task"
}

variable "ami_id" {
  description = "Ubuntu 24.04 AMI. The cloud-init uses apt and ufw, so it has to be Ubuntu."
  type        = string
  default     = "ami-0e86e20dae9224db8"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block of the public subnet, must be inside vpc_cidr."
  type        = string
  default     = "10.0.1.0/24"
}

variable "ssh_cidr" {
  description = "The only CIDR allowed to SSH to the instance, for example 203.0.113.10/32."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_cidr, 0)) && var.ssh_cidr != "0.0.0.0/0"
    error_message = "ssh_cidr must be a valid CIDR and not 0.0.0.0/0."
  }
}

variable "admin_user" {
  description = "Name of the non-root user created by cloud-init (passwordless sudo)."
  type        = string
  default     = "deploy"
}

variable "ssh_public_key" {
  description = "Public key for admin_user. Empty means no key is added."
  type        = string
  default     = ""
}
