variable "region" {
  type    = string
  default = "us-east-1"
}

variable "ami_id" {
  description = "Placeholder Ubuntu AMI. Never actually launched in this task."
  type        = string
  default     = "ami-0c7217cdde317cfec"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "app_port" {
  description = "Must match PORT/EXPOSE in intern-task-app/Dockerfile."
  type        = number
  default     = 5000
}

variable "ssh_cidr" {
  description = "The single CIDR allowed to SSH in, e.g. 203.0.113.10/32. No default on purpose."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_cidr, 0)) && var.ssh_cidr != "0.0.0.0/0"
    error_message = "ssh_cidr must be a valid CIDR and must not be 0.0.0.0/0."
  }
}

variable "admin_user" {
  type    = string
  default = "deploy"
}

variable "ssh_public_key" {
  description = "Public key for the admin user. Empty means no key is installed."
  type        = string
  default     = ""
}
