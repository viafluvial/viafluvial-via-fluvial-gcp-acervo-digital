output "project_id" {
  description = "Projeto GCP onde os recursos de acervo foram criados."
  value       = var.project_id
}

output "region" {
  description = "Regiao utilizada nesta stack."
  value       = var.region
}

output "public_media_bucket_name" {
  description = "Bucket de midia aprovada/publica."
  value       = module.storage.public_media_bucket_name
}

output "quarantine_bucket_name" {
  description = "Bucket de quarentena para uploads pendentes."
  value       = module.storage.quarantine_bucket_name
}

output "private_documents_bucket_name" {
  description = "Bucket de documentos privados."
  value       = module.storage.private_documents_bucket_name
}

output "cdn_base_url" {
  description = "URL base da CDN/Load Balancer quando habilitado."
  value       = module.cdn.cdn_base_url
}

output "public_media_backend_bucket_name" {
  description = "Nome do backend bucket usado pela CDN para midia publica."
  value       = module.cdn.public_media_backend_bucket_name
}

output "acervo_api_service_account_email" {
  description = "Email da SA usada pela API de acervo."
  value       = module.iam.acervo_api_service_account_email
}

output "acervo_admin_service_account_email" {
  description = "Email da SA de administracao/processamento, quando habilitada."
  value       = module.iam.acervo_admin_service_account_email
}

output "cdn_ip_address" {
  description = "IP global reservado para CDN/LB."
  value       = module.cdn.cdn_ip_address
}
