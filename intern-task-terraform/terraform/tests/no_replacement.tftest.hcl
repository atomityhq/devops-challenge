# Stateful check that re-planning does not replace the instance.
#
# A plan from empty state always says "create", so it cannot show this, and a
# mock_provider never reports a forced replacement. This test uses the real
# AWS provider against moto (a local AWS API emulator): apply first, then
# plan changes on top of real state.
#
#   docker run -d --name moto -p 5000:5000 motoserver/moto:5.2.7
#   terraform init && terraform test
#
# CI runs the same thing, with moto as a service container.

provider "aws" {
  region     = "eu-central-1"
  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
  skip_metadata_api_check     = true

  # Hard-coded so this test can never reach real AWS.
  endpoints {
    ec2 = "http://localhost:5000"
    sts = "http://localhost:5000"
  }
}

variables {
  ssh_cidr = "203.0.113.7/32"
  # An AMI that exists in moto.
  ami_id = "ami-12c6146b"
}

run "create" {
  command = apply
}

# Something unrelated to user_data changes. The SG rule and the instance's
# SshCidr tag change in place; the instance keeps its id (an unknown id in the
# plan means it would be replaced).
run "change_ssh_cidr" {
  command = plan

  variables {
    ssh_cidr = "198.51.100.0/24"
  }

  assert {
    condition     = aws_instance.app.id == run.create.instance_id
    error_message = "Changing ssh_cidr would replace the instance."
  }

  # The tag is how the new CIDR reaches ufw on the running instance.
  assert {
    condition     = aws_instance.app.tags["SshCidr"] == "198.51.100.0/24"
    error_message = "The new ssh_cidr would not reach the instance's SshCidr tag."
  }
}

# Something that does change user_data: adding an SSH key after creation.
# The instance must neither be replaced nor stopped to rewrite user_data.
run "change_user_data" {
  command = plan

  variables {
    ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAddedLaterForThisTest test@example"
  }

  assert {
    condition     = aws_instance.app.id == run.create.instance_id
    error_message = "A user_data change would replace the instance."
  }

  # "== false" rather than "!": Terraform 1.12.0 panics while printing a
  # failed assertion that starts with "!".
  assert {
    condition     = strcontains(aws_instance.app.user_data, "AddedLaterForThisTest") == false
    error_message = "The plan would update user_data on the running instance (stop/start)."
  }
}
