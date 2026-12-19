variable "docker_host" {
  description = "Docker daemon endpoint"
  type        = string
}

variable "image_ref" {
  description = "Application image reference pinned to its digest"
  type        = string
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

variable "public_url" {
  description = "Public URL of the student's space"
  type        = string
}
