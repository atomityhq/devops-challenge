variable "ssh_allowed_cidr" {
  description = "IPv4 CIDR allowed to connect to the instance over SSH."
  type        = string

  validation {
    condition = try(
      cidrnetmask(var.ssh_allowed_cidr) != "" &&
      tonumber(split("/", var.ssh_allowed_cidr)[1]) > 0,
      false
    )
    error_message = "Enter a valid IPv4 CIDR with a prefix from /1 to /32."
  }
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance in us-east-1."
  type        = string
  default     = "ami-0123456789abcdef0"
}