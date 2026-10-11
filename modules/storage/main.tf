locals {
  quarantine_labels = merge(var.labels, {
    data_classification = "restricted"
  })

  public_media_labels = merge(var.labels, {
    data_classification = "public"
  })

  private_documents_labels = merge(var.labels, {
    data_classification = "private"
  })
}

resource "google_storage_bucket" "quarantine" {
  name                        = var.quarantine_bucket_name
  project                     = var.project_id
  location                    = var.region
  storage_class               = var.quarantine_storage_class
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = var.force_destroy
  labels                      = local.quarantine_labels

  versioning {
    enabled = var.enable_versioning
  }

  dynamic "lifecycle_rule" {
    for_each = var.enable_lifecycle ? [1] : []
    content {
      condition {
        age = var.quarantine_retention_days
      }
      action {
        type = "Delete"
      }
    }
  }
}

resource "google_storage_bucket" "public_media" {
  name                        = var.public_media_bucket_name
  project                     = var.project_id
  location                    = var.region
  storage_class               = var.public_media_storage_class
  uniform_bucket_level_access = true
  public_access_prevention    = var.public_media_public_access_prevention
  force_destroy               = var.force_destroy
  labels                      = local.public_media_labels

  versioning {
    enabled = var.enable_versioning
  }

  dynamic "cors" {
    for_each = length(var.allowed_cors_origins) > 0 ? [1] : []
    content {
      origin          = var.allowed_cors_origins
      method          = var.allowed_cors_methods
      response_header = ["Content-Type", "Cache-Control", "ETag"]
      max_age_seconds = var.cors_max_age_seconds
    }
  }

  dynamic "lifecycle_rule" {
    for_each = var.enable_lifecycle && var.enable_versioning ? [1] : []
    content {
      condition {
        days_since_noncurrent_time = var.public_media_noncurrent_retention_days
      }
      action {
        type = "Delete"
      }
    }
  }
}

resource "google_storage_bucket" "private_documents" {
  name                        = var.private_documents_bucket_name
  project                     = var.project_id
  location                    = var.region
  storage_class               = var.private_documents_storage_class
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = var.force_destroy
  labels                      = local.private_documents_labels

  versioning {
    enabled = var.enable_versioning
  }

  dynamic "lifecycle_rule" {
    for_each = var.enable_lifecycle && var.enable_versioning ? [1] : []
    content {
      condition {
        days_since_noncurrent_time = var.private_documents_retention_days
      }
      action {
        type = "Delete"
      }
    }
  }
}
