variable "docker_host" {
  description = "Docker daemon endpoint"
  type        = string
}

variable "port" {
  description = "External port for the reverse proxy"
  type        = number
}

variable "bind_ip" {
  description = "IP address for the reverse proxy"
  type        = string
}

variable "public_url" {
  description = "Public URL of the deployed infrastructure"
  type        = string
}