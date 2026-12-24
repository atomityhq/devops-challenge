provider "aws" {
  region = var.aws_region

  # The three skip flags the task asks for: they let `terraform plan` resolve the
  # whole graph and produce a real plan with fake credentials, without any API
  # call to AWS (no STS caller-identity lookup, no account-id lookup, and no
  # check that the region string exists). Nothing in this module is ever applied.
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
}
