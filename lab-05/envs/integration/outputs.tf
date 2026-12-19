output "url" {
  description = "Public URL of the environment"
  value       = "${trimsuffix(var.public_url, "/")}/integration/"
}
