variable "region" {
  type    = string
  default = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu 24.04 amd64 example in us-east-1. Check the region before real use."
  type        = string
  default     = "ami-0e86e20dae9224db8"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "ssh_cidr" {
  description = "One IPv4 network in canonical CIDR form, preferably a trusted /32."
  type        = string
  nullable    = false

  validation {
    condition = try(
      cidrnetmask(var.ssh_cidr) != "0.0.0.0" &&
      cidrhost(var.ssh_cidr, 0) == split("/", var.ssh_cidr)[0],
      false
    )
    error_message = "Use a canonical IPv4 SSH CIDR with a prefix from /1 to /32."
  }
}
