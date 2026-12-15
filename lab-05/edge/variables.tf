variable "docker_host" {
  description = "Docker daemon endpoint"
  type        = string
}

variable "port" {
  description = "The single published port allocated to this space"
  type        = number
}

variable "bind_ip" {
  description = "Loopback address for the published port"
  type        = string

  validation {
    condition     = var.bind_ip == "127.0.0.1"
    error_message = "The edge must bind to 127.0.0.1 only."
  }
}

variable "public_url" {
  description = "Public URL of this student's space"
  type        = string
}
