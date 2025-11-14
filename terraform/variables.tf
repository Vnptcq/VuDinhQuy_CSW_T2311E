variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "prod"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod"
  }
}

variable "app_name" {
  description = "Application name"
  type        = string
  default     = "fpt-employee"
}

variable "postgres_admin_login" {
  description = "PostgreSQL admin username"
  type        = string
  default     = "fptadmin"
  sensitive   = true
}

variable "container_image" {
  description = "Container image name (e.g., myregistry.azurecr.io/fpt-employee:latest). Leave empty to use ACR."
  type        = string
  default     = ""
}

