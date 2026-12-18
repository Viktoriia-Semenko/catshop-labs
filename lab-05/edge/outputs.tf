output "url" {
  description = "Public URL of the edge"
  value       = var.public_url
}

output "network_name" {
  description = "Shared network joined by both environment proxies"
  value       = docker_network.edge.name
}
