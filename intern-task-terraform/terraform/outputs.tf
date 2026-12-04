output "app_port" {
  description = "The port the app listens on, read from intern-task-app's Dockerfile."
  value       = local.app_port
}
