terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region

  # Lets `terraform plan` run with fake credentials, as the task asks.
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}
