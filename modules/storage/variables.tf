variable "project_id" {
  description = "ID do projeto GCP onde os buckets serao criados."
  type        = string
}

variable "region" {
  description = "Regiao padrao para recursos regionais. Buckets GCS usam location."
  type        = string
}

variable "environment" {
  description = "Ambiente atual (dsv, hml, prd)."
  type        = string
}

variable "labels" {
  description = "Labels padrao aplicadas aos recursos."
  type        = map(string)
  default     = {}
}

variable "quarantine_bucket_name" {
  description = "Nome do bucket de quarentena."
  type        = string
}

variable "public_media_bucket_name" {
  description = "Nome do bucket publico de midia aprovada."
  type        = string
}

variable "private_documents_bucket_name" {
  description = "Nome do bucket privado de documentos."
  type        = string
}

variable "force_destroy" {
  description = "Permite apagar buckets nao vazios quando true."
  type        = bool
  default     = false
}

variable "enable_versioning" {
  description = "Habilita versionamento dos buckets quando true."
  type        = bool
  default     = false
}

variable "enable_lifecycle" {
  description = "Habilita regras de lifecycle quando true."
  type        = bool
  default     = true
}

variable "quarantine_retention_days" {
  description = "Dias para remocao de objetos na quarentena."
  type        = number
  default     = 30
}

variable "private_documents_retention_days" {
  description = "Dias para remocao de versoes antigas de documentos privados."
  type        = number
  default     = 3650
}

variable "public_media_noncurrent_retention_days" {
  description = "Dias para remover versoes nao correntes em midia publica."
  type        = number
  default     = 90
}

variable "allowed_cors_origins" {
  description = "Origens permitidas para CORS no bucket publico."
  type        = list(string)
  default     = []
}

variable "allowed_cors_methods" {
  description = "Metodos HTTP permitidos para CORS no bucket publico."
  type        = list(string)
  default     = ["GET", "HEAD", "OPTIONS"]
}

variable "cors_max_age_seconds" {
  description = "Tempo maximo de cache do preflight CORS."
  type        = number
  default     = 3600
}

variable "public_media_storage_class" {
  description = "Classe de armazenamento do bucket de midia publica."
  type        = string
  default     = "STANDARD"
}

variable "public_media_public_access_prevention" {
  description = "Valor de PAP do bucket de midia publica. Use null para remover PAP explicito no bucket e herdar da org policy."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition = var.public_media_public_access_prevention == null ? true : contains([
      "enforced",
      "inherited"
    ], lower(var.public_media_public_access_prevention))
    error_message = "public_media_public_access_prevention deve ser null, enforced ou inherited."
  }
}

variable "quarantine_storage_class" {
  description = "Classe de armazenamento do bucket de quarentena."
  type        = string
  default     = "STANDARD"
}

variable "private_documents_storage_class" {
  description = "Classe de armazenamento do bucket de documentos privados."
  type        = string
  default     = "STANDARD"
}
