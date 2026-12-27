terraform {
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  # This assessment plans with dummy credentials and no AWS account.
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}
