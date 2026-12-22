terraform {
  required_version = ">= 1.12.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region

  # Lets plan run with fake credentials; nothing here is ever applied.
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}
