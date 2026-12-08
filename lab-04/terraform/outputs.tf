output "url" {
  description = "Public URL of the deployed infrastructure"
  value       = trimsuffix(var.public_url, "/")
}