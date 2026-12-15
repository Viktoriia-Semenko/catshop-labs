variable "environment" {
  description = "Deployment environment name"
  type        = string

  validation {
    condition     = contains(["integration", "prod"], var.environment)
    error_message = "Use integration or prod."
  }
}

variable "edge_network" {
  description = "Existing shared edge network"
  type        = string
  default     = "lab05-edge"
}

variable "image_ref" {
  description = "Application image reference pinned to its digest"
  type        = string

  validation {
    condition     = can(regex("^[^@]+@sha256:[0-9a-f]{64}$", var.image_ref))
    error_message = "The application image must be pinned to a sha256 digest."
  }
}

variable "db_password" {
  description = "PostgreSQL password from the environment secret"
  type        = string
  sensitive   = true
}

variable "app_secret" {
  description = "Application secret from the environment secret"
  type        = string
  sensitive   = true
}

variable "cat_greeting" {
  description = "Greeting from the environment variable"
  type        = string
}
