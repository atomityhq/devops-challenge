variable "aws_region" {
  description = "AWS region where the application infrastructure will be created."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu 22.04 LTS AMI ID for the selected AWS region."
  type        = string
  default     = "ami-0c7217cdde317cfec"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "ssh_cidr" {
  description = "Single trusted IPv4 CIDR allowed to access SSH."
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.ssh_cidr)) &&
      var.ssh_cidr != "0.0.0.0/0"
    )
    error_message = "ssh_cidr must be a valid IPv4 CIDR and must not allow SSH from the entire internet."
  }
}
