variable "ssh_cidr" {
  description = "The only CIDR allowed to SSH in, e.g. your own IP as x.x.x.x/32."
  type        = string
  # No default: there is no sensible default for "my IP".

  validation {
    # cidrnetmask only accepts IPv4 CIDRs, which is what the SG rule takes.
    condition     = can(cidrnetmask(var.ssh_cidr)) && !endswith(var.ssh_cidr, "/0")
    error_message = "ssh_cidr must be an IPv4 CIDR such as 203.0.113.7/32, and not a /0."
  }
}

variable "region" {
  description = "AWS region."
  type        = string
  default     = "eu-central-1"
}

variable "availability_zone" {
  description = "AZ for the subnet. A variable rather than a data source, so plan works without AWS."
  type        = string
  default     = "eu-central-1a"
}

variable "ami_id" {
  description = "Ubuntu 24.04 LTS amd64 AMI for the region (Canonical, eu-central-1, build 20261211). Never launched here."
  type        = string
  default     = "ami-0df3d37ad3ab4a76e"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "ssh_public_key" {
  description = "Optional public key for the deploy user."
  type        = string
  default     = null
}

variable "vpc_cidr" {
  description = "CIDR for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR for the public subnet."
  type        = string
  default     = "10.0.1.0/24"
}
