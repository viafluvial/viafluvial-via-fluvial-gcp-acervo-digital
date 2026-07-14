output "public_media_backend_bucket_name" {
  description = "Nome do backend bucket da CDN para midia publica."
  value       = local.cdn_enabled ? google_compute_backend_bucket.public_media[0].name : null
}

output "cdn_ip_address" {
  description = "IP global da CDN/Load Balancer."
  value       = local.cdn_enabled ? google_compute_global_address.cdn[0].address : null
}

output "cdn_base_url" {
  description = "URL base para consumo da CDN."
  value = local.cdn_enabled ? (
    local.https_enabled ? "https://${var.cdn_domain}" : "http://${google_compute_global_address.cdn[0].address}"
  ) : null
}
