locals {
  app_directory = "${path.module}/../../intern-task-app"

  dockerfile = file("${local.app_directory}/Dockerfile")
  app_source = file("${local.app_directory}/app/app.py")

  app_port = tonumber(
    regex("(?m)^EXPOSE[ \t]+([0-9]+)", local.dockerfile)[0]
  )

  common_tags = {
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}