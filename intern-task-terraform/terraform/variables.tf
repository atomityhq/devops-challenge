
variable "aws_region" {
  description = "AWS region where infrastructure will be created."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Name prefix for infrastructure resources."
  type        = string
  default     = "intern-task"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,30}$", var.project_name))
    error_message = "Project name must start with a lowercase letter and contain only lowercase letters, numbers and hyphens."
  }
}


variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition = try(
      can(cidrnetmask(var.vpc_cidr)) &&
      tonumber(split("/", var.vpc_cidr)[1]) >= 16 &&
      tonumber(split("/", var.vpc_cidr)[1]) <= 28,
      false
    )
    error_message = "VPC CIDR must be a valid IPv4 CIDR with a prefix between /16 and /28."
  }
}

variable "public_subnet_cidr" {
  description = "IPv4 CIDR block for the public subnet."
  type        = string
  default     = "10.0.1.0/24"

  validation {
    condition = try(
      can(cidrnetmask(var.public_subnet_cidr)) &&
      tonumber(split("/", var.public_subnet_cidr)[1]) >= 16 &&
      tonumber(split("/", var.public_subnet_cidr)[1]) <= 28 &&
      tonumber(split("/", var.public_subnet_cidr)[1]) >= tonumber(split("/", var.vpc_cidr)[1]) &&
      cidrhost(
        "${cidrhost(var.public_subnet_cidr, 0)}/${split("/", var.vpc_cidr)[1]}",
        0
      ) == cidrhost(var.vpc_cidr, 0),
      false
    )
    error_message = "Public subnet CIDR must have a prefix between /16 and /28 and must be contained within the VPC CIDR."
  }
}


variable "availability_zone" {
  description = "Optional availability zone for the public subnet."
  type        = string
  default     = null
}

variable "ami_id" {
  description = "Ubuntu 24.04 LTS x86_64 AMI ID for the selected AWS region."
  type        = string

  validation {
    condition     = can(regex("^ami-([0-9a-f]{8}|[0-9a-f]{17})$", var.ami_id))
    error_message = "AMI ID must be a valid AWS AMI identifier."
  }
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "ssh_allowed_cidr" {
  description = "Restricted IPv4 CIDR permitted to access SSH at the security group level."
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.ssh_allowed_cidr)) &&
      try(tonumber(split("/", var.ssh_allowed_cidr)[1]) >= 1, false)
    )
    error_message = "SSH CIDR must be a valid IPv4 CIDR and must not allow unrestricted internet access."
  }
}

variable "app_port" {
  description = "TCP port used by the application."
  type        = number
  default     = 5000

  validation {
    condition = (
      var.app_port >= 1024 &&
      var.app_port <= 65535 &&
      floor(var.app_port) == var.app_port
    )
    error_message = "Application port must be an integer between 1024 and 65535."
  }
}

variable "admin_username" {
  description = "Non-root administrative user created during bootstrapping."
  type        = string
  default     = "devops"

  validation {
    condition = (
      can(regex("^[a-z_][a-z0-9_-]{0,31}$", var.admin_username)) &&
      var.admin_username != "root"
    )
    error_message = "Administrative username must be a valid non-root Linux username."
  }
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 10

  validation {
    condition = (
      var.root_volume_size >= 10 &&
      floor(var.root_volume_size) == var.root_volume_size
    )
    error_message = "Root volume size must be an integer of at least 10 GiB."
  }
}

variable "offline_plan" {
  description = "Skip selected AWS provider checks for local planning with dummy credentials."
  type        = bool
  default     = false
}
