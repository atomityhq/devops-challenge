locals {
  app_port = 5000

  app_source_dir = "${path.module}/../../intern-task-app"

  app_context_files = [
    for relative_path in fileset(local.app_source_dir, "**") : {
      path    = "/opt/intern-task-app/${relative_path}"
      content = filebase64("${local.app_source_dir}/${relative_path}")
    }
    if !contains(split("/", relative_path), ".git") &&
    !contains(split("/", relative_path), ".venv") &&
    !contains(split("/", relative_path), "venv") &&
    !contains(split("/", relative_path), "__pycache__") &&
    !contains(split("/", relative_path), ".pytest_cache") &&
    !contains(split("/", relative_path), ".mypy_cache") &&
    !contains(split("/", relative_path), ".ruff_cache") &&
    !can(regex("(^|/)\\.env", relative_path)) &&
    !endswith(relative_path, ".pyc") &&
    !endswith(relative_path, ".DS_Store")
  ]
}
