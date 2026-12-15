variable "region" {
  description = "AWS region used for the example infrastructure."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "A plausible Amazon Linux AMI ID for the selected region."
  type        = string
  default     = "ami-0c02fb55956c7d316"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "ssh_cidr" {
  description = "One IPv4 address allowed to connect over SSH, in /32 CIDR form."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr)) && can(regex("/32$", var.ssh_cidr))
    error_message = "ssh_cidr must be one IPv4 address with a /32 mask."
  }
}

variable "app_port" {
  description = "Port the application listens on, as configured in the Dockerfile."
  type        = number
  default     = 8080

  validation {
    condition     = var.app_port > 0 && var.app_port < 65536 && floor(var.app_port) == var.app_port
    error_message = "app_port must be an integer between 1 and 65535."
  }
}
