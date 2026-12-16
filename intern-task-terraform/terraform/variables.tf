variable "aws_region" {
  description = "AWS region for the VPC and instance."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Ubuntu AMI ID in the selected region."
  type        = string
  default     = "ami-020cba7c55df1f615"
}

variable "instance_type" {
  description = "EC2 instance type for the app."
  type        = string
  default     = "t3.micro"
}

variable "ssh_cidr" {
  description = "Single IPv4 CIDR allowed to reach SSH at the security group, such as 203.0.113.10/32."
  type        = string

  validation {
    condition     = try(cidrnetmask(var.ssh_cidr) != "0.0.0.0", false)
    error_message = "Provide a single IPv4 CIDR with a prefix between /1 and /32."
  }
}
