# Run: terraform test   (needs the fake AWS_* env vars from the README)
run "least_privilege_and_port" {
  command = plan

  variables {
    ssh_cidr = "203.0.113.4/32"
  }

  assert {
    condition     = output.app_port == 8080
    error_message = "app port should come from the Dockerfile (8080)"
  }

  assert {
    condition     = length(aws_security_group.app.ingress) == 2
    error_message = "only SSH and the app port may be open"
  }

  assert {
    condition     = alltrue([for r in aws_security_group.app.ingress : r.from_port != 22 || !contains(r.cidr_blocks, "0.0.0.0/0")])
    error_message = "SSH must never be open to the world"
  }

  assert {
    condition     = strcontains(local.user_data, "${local.app_port}/tcp")
    error_message = "host firewall must allow the app port"
  }
}
