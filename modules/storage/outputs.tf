output "quarantine_bucket_name" {
  description = "Nome do bucket de quarentena."
  value       = google_storage_bucket.quarantine.name
}

output "public_media_bucket_name" {
  description = "Nome do bucket de midia publica aprovada."
  value       = google_storage_bucket.public_media.name
}

output "private_documents_bucket_name" {
  description = "Nome do bucket de documentos privados."
  value       = google_storage_bucket.private_documents.name
}
