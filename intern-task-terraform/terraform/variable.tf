variable "environment" {
  type = string
}

variable "instance_type" {
  type    = string
}

variable "ami" {
  type = string
}

variable "public-subnet-cidr-block" {
  type = string
}

variable "ssh-subnet-cidr-block" {
  type = string
}
