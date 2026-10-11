variable "project_id" {
  description = "Projeto GCP existente da foundation onde os recursos de acervo serao criados."
  type        = string
}

variable "region" {
  description = "Regiao principal do modulo de acervo digital."
  type        = string
}

variable "environment" {
  description = "Ambiente alvo da stack de acervo digital."
  type        = string

  validation {
    condition     = contains(["dsv", "hml", "prd"], var.environment)
    error_message = "environment deve ser dsv, hml ou prd."
  }
}

variable "prefix" {
  description = "Prefixo de naming para recursos deste modulo."
  type        = string
}

variable "labels" {
  description = "Labels extras para merge com labels padrao do modulo."
  type        = map(string)
  default     = {}
}

variable "enable_cdn" {
  description = "Quando true cria backend bucket + LB global com Cloud CDN para midia publica."
  type        = bool
  default     = true
}

variable "enable_https" {
  description = "Quando true e cdn_domain estiver preenchido, cria listener HTTPS com certificado gerenciado."
  type        = bool
  default     = true
}

variable "enable_versioning" {
  description = "Habilita versionamento de buckets."
  type        = bool
  default     = false
}

variable "enable_lifecycle" {
  description = "Habilita regras de lifecycle nos buckets."
  type        = bool
  default     = true
}

variable "allowed_cors_origins" {
  description = "Origens permitidas para CORS no bucket publico."
  type        = list(string)
  default     = []
}

variable "cdn_domain" {
  description = "Dominio da CDN. Nao altera DNS automaticamente."
  type        = string
  default     = ""
}

variable "public_media_bucket_name" {
  description = "Nome explicito do bucket de midia publica. Se vazio usa naming padrao."
  type        = string
  default     = ""
}

variable "quarantine_bucket_name" {
  description = "Nome explicito do bucket de quarentena. Se vazio usa naming padrao."
  type        = string
  default     = ""
}

variable "private_documents_bucket_name" {
  description = "Nome explicito do bucket de documentos privados. Se vazio usa naming padrao."
  type        = string
  default     = ""
}

variable "force_destroy" {
  description = "Permite apagar buckets nao vazios quando true."
  type        = bool
  default     = false
}

variable "create_admin_service_account" {
  description = "Quando true cria service account de administracao do acervo."
  type        = bool
  default     = true
}

variable "grant_api_private_documents_read" {
  description = "Quando true permite leitura do bucket privado para SA da API."
  type        = bool
  default     = false
}

variable "quarantine_retention_days" {
  description = "Dias para remocao de objetos da quarentena."
  type        = number
  default     = 30
}

variable "private_documents_retention_days" {
  description = "Dias para remocao de versoes antigas de documentos privados."
  type        = number
  default     = 3650
}

variable "public_media_noncurrent_retention_days" {
  description = "Dias para remocao de versoes nao correntes da midia publica."
  type        = number
  default     = 90
}

variable "public_media_public_access_prevention" {
  description = "Valor de PAP para o bucket de midia publica. Use null para remover PAP explicito no bucket."
  type        = string
  default     = null
  nullable    = true
}

variable "enable_public_media_anonymous_read" {
  description = "Quando true concede leitura anonima (allUsers) no bucket de midia publica."
  type        = bool
  default     = false
}

variable "public_media_anonymous_roles" {
  description = "Roles anonimas (allUsers) no bucket de midia publica."
  type        = list(string)
  default     = ["roles/storage.objectViewer"]
}
