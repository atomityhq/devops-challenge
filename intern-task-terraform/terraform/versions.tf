terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      # >= 4.37 is the floor because that is the release that introduced
      # `user_data_replace_on_change` on aws_instance, which is how this module
      # keeps a user_data change from forcing instance replacement.
      version = "~> 5.0"
    }
  }
}
