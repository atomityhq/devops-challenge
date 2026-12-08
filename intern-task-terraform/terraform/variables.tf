
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ssh_allowed_cidr" {
  description = "CIDR block allowed to access SSH"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_allowed_cidr)) && var.ssh_allowed_cidr != "0.0.0.0/0"
    error_message = "Provide a valid, restricted IPv4 CIDR for SSH access."
  }
}

variable "app_port" {
  description = "Port on which the Python application listens"
  type        = number
  default     = 5000
}


variable "ami_id" {
  description = "Ubuntu Server 24.04 LTS AMI ID for the selected AWS region"
  type        = string
  default     = "ami-1234567890abcdef0"
}
