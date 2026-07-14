project_id  = "vfa-plataforma-dsv-xxxx"
region      = "us-central1"
environment = "dsv"
prefix      = "viafluvial"

enable_cdn        = true
enable_https      = false
cdn_domain        = ""
enable_versioning = true
enable_lifecycle  = true
force_destroy     = false

create_admin_service_account     = true
grant_api_private_documents_read = false

quarantine_retention_days              = 30
private_documents_retention_days       = 3650
public_media_noncurrent_retention_days = 90

allowed_cors_origins = [
  "http://localhost:8080",
  "https://dsv.viafluvial.com.br"
]

labels = {
  repository = "viafluvial-via-fluvial-gcp-acervo-digital"
}