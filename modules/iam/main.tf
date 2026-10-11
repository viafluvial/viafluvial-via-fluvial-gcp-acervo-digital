locals {
  api_account_id   = "sa-acervo-api-${var.environment}"
  admin_account_id = "sa-acervo-admin-${var.environment}"
}

resource "google_service_account" "api" {
  project      = var.project_id
  account_id   = local.api_account_id
  display_name = "Acervo Digital API ${upper(var.environment)}"
  description  = "Service account da API de acervo digital."
}

resource "google_service_account" "admin" {
  count        = var.create_admin_service_account ? 1 : 0
  project      = var.project_id
  account_id   = local.admin_account_id
  display_name = "Acervo Digital Admin ${upper(var.environment)}"
  description  = "Service account de administracao/processamento do acervo digital."
}

resource "google_storage_bucket_iam_member" "api_quarantine" {
  for_each = toset(var.api_quarantine_roles)
  bucket   = var.quarantine_bucket_name
  role     = each.value
  member   = "serviceAccount:${google_service_account.api.email}"
}

resource "google_storage_bucket_iam_member" "api_public_media" {
  for_each = toset(var.api_public_media_roles)
  bucket   = var.public_media_bucket_name
  role     = each.value
  member   = "serviceAccount:${google_service_account.api.email}"
}

resource "google_storage_bucket_iam_member" "api_private_documents" {
  for_each = var.grant_api_private_documents_read ? toset(var.api_private_documents_roles) : toset([])
  bucket   = var.private_documents_bucket_name
  role     = each.value
  member   = "serviceAccount:${google_service_account.api.email}"
}

resource "google_storage_bucket_iam_member" "admin_quarantine" {
  for_each = var.create_admin_service_account ? toset(var.admin_quarantine_roles) : toset([])
  bucket   = var.quarantine_bucket_name
  role     = each.value
  member   = "serviceAccount:${google_service_account.admin[0].email}"
}

resource "google_storage_bucket_iam_member" "admin_public_media" {
  for_each = var.create_admin_service_account ? toset(var.admin_public_media_roles) : toset([])
  bucket   = var.public_media_bucket_name
  role     = each.value
  member   = "serviceAccount:${google_service_account.admin[0].email}"
}

resource "google_storage_bucket_iam_member" "admin_private_documents" {
  for_each = var.create_admin_service_account ? toset(var.admin_private_documents_roles) : toset([])
  bucket   = var.private_documents_bucket_name
  role     = each.value
  member   = "serviceAccount:${google_service_account.admin[0].email}"
}

resource "google_storage_bucket_iam_member" "public_media_anonymous" {
  for_each = var.enable_public_media_anonymous_read ? toset(var.public_media_anonymous_roles) : toset([])
  bucket   = var.public_media_bucket_name
  role     = each.value
  member   = "allUsers"
}
