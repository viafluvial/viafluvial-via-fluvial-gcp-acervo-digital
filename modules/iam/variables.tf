variable "project_id" {
  description = "ID do projeto GCP."
  type        = string
}

variable "environment" {
  description = "Ambiente atual (dsv, hml, prd)."
  type        = string
}

variable "prefix" {
  description = "Prefixo base para naming."
  type        = string
}

variable "quarantine_bucket_name" {
  description = "Nome do bucket de quarentena."
  type        = string
}

variable "public_media_bucket_name" {
  description = "Nome do bucket de midia publica."
  type        = string
}

variable "private_documents_bucket_name" {
  description = "Nome do bucket de documentos privados."
  type        = string
}

variable "create_admin_service_account" {
  description = "Quando true cria a service account administrativa."
  type        = bool
  default     = true
}

variable "grant_api_private_documents_read" {
  description = "Quando true concede leitura no bucket privado para a SA de API."
  type        = bool
  default     = false
}

variable "api_quarantine_roles" {
  description = "Roles da SA de API no bucket de quarentena."
  type        = list(string)
  default = [
    "roles/storage.objectCreator",
    "roles/storage.objectViewer"
  ]
}

variable "api_public_media_roles" {
  description = "Roles da SA de API no bucket de midia publica (publicar grava/copia a midia aprovada)."
  type        = list(string)
  default = [
    "roles/storage.objectUser"
  ]
}

variable "api_private_documents_roles" {
  description = "Roles da SA de API no bucket de documentos privados (envio, leitura e remocao de documentos)."
  type        = list(string)
  default = [
    "roles/storage.objectUser"
  ]
}

variable "admin_quarantine_roles" {
  description = "Roles da SA administrativa no bucket de quarentena."
  type        = list(string)
  default = [
    "roles/storage.objectAdmin"
  ]
}

variable "admin_public_media_roles" {
  description = "Roles da SA administrativa no bucket de midia publica."
  type        = list(string)
  default = [
    "roles/storage.objectAdmin"
  ]
}

variable "admin_private_documents_roles" {
  description = "Roles da SA administrativa no bucket de documentos privados. Em producao a API de acervo roda com esta SA (identidade da VM api-worker-1), entao ela precisa gravar e remover documentos."
  type        = list(string)
  default = [
    "roles/storage.objectUser"
  ]
}

variable "enable_public_media_anonymous_read" {
  description = "Quando true concede leitura anonima (allUsers) no bucket de midia publica."
  type        = bool
  default     = false
}

variable "public_media_anonymous_roles" {
  description = "Roles anonimas (allUsers) no bucket de midia publica."
  type        = list(string)
  default = [
    "roles/storage.objectViewer"
  ]
}
