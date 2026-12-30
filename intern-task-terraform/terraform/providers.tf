provider "aws" {
  region = var.aws_region

  # No real account is used: these let plan run with fake credentials.
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true

  default_tags {
    tags = {
      Project   = local.name
      ManagedBy = "terraform"
    }
  }
}
