variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "ami_id" {
  type    = string
  default = "ami-0c7217cdde317cfec" # Ubuntu 22.04 LTS (us-east-1)
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "app_port" {
  type    = number
  default = 5000
}

variable "ssh_cidr" {
  type        = string
  description = "Single CIDR allowed to SSH (e.g. 203.0.113.10/32)"
}

variable "key_name" {
  type        = string
  description = "EC2 key pair name for SSH access"
  default     = "intern-task-key"
}
