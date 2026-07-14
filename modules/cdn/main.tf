locals {
  cdn_enabled   = var.enable_cdn
  https_enabled = var.enable_cdn && var.enable_https && var.cdn_domain != ""
}

resource "google_compute_global_address" "cdn" {
  count   = local.cdn_enabled ? 1 : 0
  project = var.project_id
  name    = "${var.name_prefix}-cdn-ip"
}

resource "google_compute_backend_bucket" "public_media" {
  count       = local.cdn_enabled ? 1 : 0
  project     = var.project_id
  name        = "${var.name_prefix}-public-media-bb"
  bucket_name = var.public_media_bucket_name
  enable_cdn  = true
}

resource "google_compute_url_map" "cdn" {
  count           = local.cdn_enabled ? 1 : 0
  project         = var.project_id
  name            = "${var.name_prefix}-cdn-url-map"
  default_service = google_compute_backend_bucket.public_media[0].id
}

resource "google_compute_target_http_proxy" "cdn" {
  count   = local.cdn_enabled ? 1 : 0
  project = var.project_id
  name    = "${var.name_prefix}-cdn-http-proxy"
  url_map = google_compute_url_map.cdn[0].id
}

resource "google_compute_global_forwarding_rule" "http" {
  count                 = local.cdn_enabled ? 1 : 0
  project               = var.project_id
  name                  = "${var.name_prefix}-cdn-http-fw"
  target                = google_compute_target_http_proxy.cdn[0].id
  ip_address            = google_compute_global_address.cdn[0].address
  port_range            = "80"
  load_balancing_scheme = "EXTERNAL_MANAGED"
}

resource "google_compute_managed_ssl_certificate" "cdn" {
  count   = local.https_enabled ? 1 : 0
  project = var.project_id
  name    = "${var.name_prefix}-cdn-cert"

  managed {
    domains = [var.cdn_domain]
  }
}

resource "google_compute_target_https_proxy" "cdn" {
  count            = local.https_enabled ? 1 : 0
  project          = var.project_id
  name             = "${var.name_prefix}-cdn-https-proxy"
  url_map          = google_compute_url_map.cdn[0].id
  ssl_certificates = [google_compute_managed_ssl_certificate.cdn[0].id]
}

resource "google_compute_global_forwarding_rule" "https" {
  count                 = local.https_enabled ? 1 : 0
  project               = var.project_id
  name                  = "${var.name_prefix}-cdn-https-fw"
  target                = google_compute_target_https_proxy.cdn[0].id
  ip_address            = google_compute_global_address.cdn[0].address
  port_range            = "443"
  load_balancing_scheme = "EXTERNAL_MANAGED"
}
