terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# The three skip_* arguments let `terraform plan` run against fake
# credentials without ever calling AWS. Nothing here is really deployed.
provider "aws" {
  region = var.region

  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}
