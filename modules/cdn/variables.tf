variable "project_id" {
  description = "ID do projeto GCP."
  type        = string
}

variable "name_prefix" {
  description = "Prefixo de naming para recursos da CDN."
  type        = string
}

variable "public_media_bucket_name" {
  description = "Nome do bucket publico de midia aprovada."
  type        = string
}

variable "enable_cdn" {
  description = "Quando true cria backend bucket + load balancer global."
  type        = bool
  default     = true
}

variable "enable_https" {
  description = "Quando true e cdn_domain informado, cria listener HTTPS com certificado gerenciado."
  type        = bool
  default     = true
}

variable "cdn_domain" {
  description = "Dominio da CDN (ex: cdn.viafluvial.com.br)."
  type        = string
  default     = ""
}
