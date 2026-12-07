
variable "ami_id" {
  description = "Ubuntu AMI ID for the EC2 instance in us-east-1"
  type        = string
  default     = "ami-04b70fa74e45c3917"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "IPv4 CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "ssh_cidr" {
  description = "Trusted IPv4 CIDR allowed for SSH access by the security group"
  type        = string
  nullable    = false

  validation {
    condition = can(cidrnetmask(var.ssh_cidr)) && try(
      tonumber(split("/", var.ssh_cidr)[1]) > 0,
      false
    )
    error_message = "Provide a valid IPv4 CIDR. SSH access from 0.0.0.0/0 is not allowed."
  }
}
