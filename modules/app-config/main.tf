
resource "local_file" "application_config" {
  filename = "${path.root}/generated/${var.application_name}${var.environment == "development" ? "" : "-${var.environment}"}.txt"

  content = <<-EOT
    Application: ${var.application_name}
    Environment: ${var.environment}
    Port: ${var.application_port}
    Managed by: Terraform
  EOT
}
