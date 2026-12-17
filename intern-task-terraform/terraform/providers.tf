provider "aws" {
  region = var.region

  # Let plan run with fake credentials and no AWS account (see README).
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}
