variable "aws_region" {
  description = "Region for the sample stack; if changed, use a matching ami_id."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu 24.04 LTS x86_64 AMI for the selected region."
  type        = string
  default     = "ami-0a084a1652a5603a3"
}

variable "ssh_cidr" {
  description = "Restricted IPv4 CIDR for the EC2 security group's SSH rule. Do not use 0.0.0.0/0."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && try(tonumber(split("/", var.ssh_cidr)[1]) > 0, false)
    error_message = "Use a restricted IPv4 CIDR, ideally a /32 for one address."
  }
}

variable "tags" {
  description = "Optional tags for the instance. Tag changes do not replace it."
  type        = map(string)
  default     = {}
}
