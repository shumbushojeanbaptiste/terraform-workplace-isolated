variable "application_name" {
  description = "Application name"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "application_port" {
  description = "Application listening port"
  type        = number
}