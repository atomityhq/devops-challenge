
locals {
  project_name = "intern-task-app"
  app_port     = 5000

  app_directory = "${path.module}/../../intern-task-app"

  dockerfile_base64 = filebase64("${local.app_directory}/Dockerfile")
  app_source_base64 = filebase64("${local.app_directory}/app/app.py")

  common_tags = {
    Project   = local.project_name
    ManagedBy = "Terraform"
  }
}
