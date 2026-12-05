locals {
  app_dir = "${path.module}/../../intern-task-app"

  # The app port is whatever the app's Dockerfile says (ENV PORT=...), not a free choice.
  # Reading it from the Dockerfile keeps one source of truth for the security group,
  # the host firewall and docker run.
  app_port = tonumber(regex("(?m)^ENV PORT=([0-9]+)", file("${local.app_dir}/Dockerfile"))[0])
}
