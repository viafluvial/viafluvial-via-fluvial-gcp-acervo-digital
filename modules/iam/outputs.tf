output "acervo_api_service_account_email" {
  description = "Email da service account da API."
  value       = google_service_account.api.email
}

output "acervo_admin_service_account_email" {
  description = "Email da service account administrativa (quando habilitada)."
  value       = var.create_admin_service_account ? google_service_account.admin[0].email : null
}
