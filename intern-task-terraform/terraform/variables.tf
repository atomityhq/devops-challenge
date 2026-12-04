variable "region" {
  description = "AWS region for every resource."
  type        = string
  default     = "us-east-1"
}

variable "availability_zone" {
  description = "AZ for the public subnet. A literal, because looking it up would call the AWS API."
  type        = string
  default     = "us-east-1a"
}

variable "ami_id" {
  description = "Ubuntu 24.04 LTS amd64 AMI in us-east-1 (Canonical, 2026-12-03). A literal: a data lookup would call the AWS API, and a newer AMI would force the instance to be replaced."
  type        = string
  default     = "ami-09b36b21bdba133c7"
}

variable "instance_type" {
  description = "EC2 instance type (amd64, to match the AMI)."
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  description = "Address range of the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Address range of the public subnet, inside vpc_cidr."
  type        = string
  default     = "10.0.1.0/24"
}

variable "ssh_cidr" {
  description = "The one CIDR allowed to reach SSH, e.g. your public IP as x.x.x.x/32. Required: there is no sensible default for 'my IP'."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && var.ssh_cidr != "0.0.0.0/0"
    error_message = "ssh_cidr must be a valid CIDR such as 203.0.113.10/32, and not 0.0.0.0/0."
  }
}

variable "ssh_public_key" {
  description = "Optional SSH public key for the deploy user. Empty means no key is installed."
  type        = string
  default     = ""
}
