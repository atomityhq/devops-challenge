variable "aws_region" {
  description = "AWS region for the VPC and instance. Choose a matching AMI when changing regions."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu 24.04 LTS amd64 AMI. The default is Canonical's us-east-1 image (20261218)."
  type        = string
  default     = "ami-0bc61800db4b2b4d5"
}

variable "instance_type" {
  description = "EC2 instance type compatible with the selected AMI."
  type        = string
  default     = "t3.micro"
}

variable "ssh_cidr" {
  description = "Trusted IPv4 network allowed to reach TCP 22 at the security group only. Use /32 for one address."
  type        = string
  nullable    = false

  validation {
    condition = try(
      cidrnetmask(var.ssh_cidr) != "0.0.0.0" && cidrsubnet(var.ssh_cidr, 0, 0) == var.ssh_cidr,
      false
    )
    error_message = "Provide a canonical IPv4 network with a /1 to /32 prefix, such as 203.0.113.10/32. Unrestricted SSH is not allowed."
  }
}
