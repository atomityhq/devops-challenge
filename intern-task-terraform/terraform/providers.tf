terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  # AWS region where the infrastructure would be created
  region = var.aws_region

  # Required by the assignment for planning with fake credentials
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}