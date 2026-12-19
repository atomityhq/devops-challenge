variable "aws_region" {
  description = "AWS region for the infrastructure"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "IP address range of the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "IP address range of the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "instance_type" {
  description = "EC2 instance size"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Ubuntu Linux AMI ID for the EC2 instance"
  type        = string

  # Example AMI for this plan-only assignment
  default = "ami-0c7217cdde317cfec"
}

variable "ssh_cidr" {
  description = "IPv4 CIDR allowed to access SSH"
  type        = string

  # No default: the user must supply an allowed network
  validation {
    condition = try(
      can(cidrnetmask(var.ssh_cidr)) &&
      tonumber(split("/", var.ssh_cidr)[1]) > 0,
      false
    )

    error_message = "Provide a valid IPv4 CIDR that does not allow the entire internet."
  }
}