terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  # The challenge is planned with fake credentials and is never applied.
  skip_credentials_validation = true
  skip_requesting_account_id   = true
  skip_region_validation      = true
}
