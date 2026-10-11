locals {
  bucket_name_prefix = lower(replace(var.prefix, "_", "-"))

  default_labels = {
    project     = "viafluvial"
    domain      = "acervo"
    environment = var.environment
    managed_by  = "terraform"
    repository  = "viafluvial-via-fluvial-gcp-acervo-digital"
    cost_center = "viafluvial"
  }

  merged_labels = merge(local.default_labels, var.labels)

  quarantine_bucket_name        = var.quarantine_bucket_name != "" ? var.quarantine_bucket_name : "${local.bucket_name_prefix}-acervo-digital-quarantine-${var.environment}"
  public_media_bucket_name      = var.public_media_bucket_name != "" ? var.public_media_bucket_name : "${local.bucket_name_prefix}-acervo-digital-public-media-${var.environment}"
  private_documents_bucket_name = var.private_documents_bucket_name != "" ? var.private_documents_bucket_name : "${local.bucket_name_prefix}-acervo-digital-private-documents-${var.environment}"

  required_apis = toset([
    "storage.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com"
  ])

  cdn_apis = var.enable_cdn ? toset(["compute.googleapis.com"]) : toset([])
}

resource "google_project_service" "required" {
  for_each           = local.required_apis
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_project_service" "cdn" {
  for_each           = local.cdn_apis
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

module "storage" {
  source = "../../modules/storage"

  project_id                             = var.project_id
  region                                 = var.region
  environment                            = var.environment
  labels                                 = local.merged_labels
  quarantine_bucket_name                 = local.quarantine_bucket_name
  public_media_bucket_name               = local.public_media_bucket_name
  private_documents_bucket_name          = local.private_documents_bucket_name
  force_destroy                          = var.force_destroy
  enable_versioning                      = var.enable_versioning
  enable_lifecycle                       = var.enable_lifecycle
  quarantine_retention_days              = var.quarantine_retention_days
  private_documents_retention_days       = var.private_documents_retention_days
  public_media_noncurrent_retention_days = var.public_media_noncurrent_retention_days
  public_media_public_access_prevention  = var.public_media_public_access_prevention
  allowed_cors_origins                   = var.allowed_cors_origins

  depends_on = [google_project_service.required]
}

module "iam" {
  source = "../../modules/iam"

  project_id                         = var.project_id
  environment                        = var.environment
  prefix                             = var.prefix
  quarantine_bucket_name             = module.storage.quarantine_bucket_name
  public_media_bucket_name           = module.storage.public_media_bucket_name
  private_documents_bucket_name      = module.storage.private_documents_bucket_name
  create_admin_service_account       = var.create_admin_service_account
  grant_api_private_documents_read   = var.grant_api_private_documents_read
  enable_public_media_anonymous_read = var.enable_public_media_anonymous_read
  public_media_anonymous_roles       = var.public_media_anonymous_roles

  depends_on = [module.storage]
}

module "cdn" {
  source = "../../modules/cdn"

  project_id               = var.project_id
  name_prefix              = "${local.bucket_name_prefix}-acervo-${var.environment}"
  public_media_bucket_name = module.storage.public_media_bucket_name
  enable_cdn               = var.enable_cdn
  enable_https             = var.enable_https
  cdn_domain               = var.cdn_domain

  depends_on = [module.storage, google_project_service.cdn]
}
