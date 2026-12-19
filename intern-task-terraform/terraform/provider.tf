provider "aws" {
  region = "eu-south-2"

  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}
