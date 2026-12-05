provider "aws" {
  region = var.region

  # No AWS account is used: these let terraform plan run with fake credentials.
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true

  default_tags {
    tags = {
      Project = "intern-task"
    }
  }
}
