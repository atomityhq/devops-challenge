locals {
  name = "intern-task-app"

  # The app is built from the other task's files, not from a copy.
  app_dir    = "${path.module}/../../intern-task-app"
  dockerfile = file("${local.app_dir}/Dockerfile")

  # The Dockerfile decides the port; everything else follows it.
  app_port = tonumber(regex("(?m)^EXPOSE\\s+(\\d+)", local.dockerfile)[0])
}
