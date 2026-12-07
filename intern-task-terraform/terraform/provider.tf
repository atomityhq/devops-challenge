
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

  # Allow Terraform to plan using fake credentials without contacting
  # AWS for credential, account ID, or region validation.
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}
