mock_provider "aws" {}

variables {
  ssh_cidr       = "203.0.113.10/32"
  ssh_public_key = "ssh-ed25519 AAAAfirst"
}

run "first" {
  command = apply
}

run "changed_key" {
  command = apply

  variables {
    ssh_public_key = "ssh-ed25519 AAAAsecond"
  }

  assert {
    condition     = output.user_data_sha == run.first.user_data_sha
    error_message = "user_data changes must be ignored"
  }
}
