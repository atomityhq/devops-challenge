variable "aws_region"{
	type = string
	default = "us-east-1"	
}

variable "ssh_allowed_cidr"{
	type = string
}

variable "ami_id"{
	type = string
	default = ""
}
