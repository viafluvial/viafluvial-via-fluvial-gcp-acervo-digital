# viafluvial-via-fluvial-gcp-acervo-digital

Repositorio Terraform para o dominio de Acervo Digital da plataforma Via Fluvial.

Escopo deste repositorio:
- Criar somente recursos de armazenamento, IAM e distribuicao de midia aprovada via Cloud CDN/Load Balancer.
- Operar em projetos ja existentes da foundation, via variavel project_id.

Fora de escopo:
- Criar ou alterar organization, folders, projetos da foundation, Shared VPC, VPC, clusters, DNS e demais componentes base.
- Criar filas, Pub/Sub, Kafka, subscriptions ou Secret Manager neste momento.

## Arquitetura Implementada

Estrutura do repositorio:

- envs/dsv
- envs/hml
- envs/prd
- modules/storage
- modules/iam
- modules/cdn

Recursos criados por ambiente:
- Bucket de quarentena privado: viafluvial-acervo-digital-quarantine-{env}
- Bucket de midia publica aprovada: viafluvial-acervo-digital-public-media-{env}
- Bucket privado de documentos: viafluvial-acervo-digital-private-documents-{env}
- Service account da API: sa-acervo-api-{env}
- Service account administrativa opcional: sa-acervo-admin-{env}
- Backend bucket para Cloud CDN (quando enable_cdn = true)
- HTTPS LB com certificado gerenciado (quando enable_https = true e cdn_domain informado)
- APIs GCP necessarias: storage.googleapis.com, logging.googleapis.com, monitoring.googleapis.com e compute.googleapis.com (somente quando CDN habilitada)

## Fluxo do Acervo

Fluxo operacional:
1. Upload entra no bucket de quarentena.
2. Backend registra metadados e estado de aprovacao.
3. Midia aprovada e promovida para bucket publico.
4. Conteudo publico e entregue via CDN/LB.
5. Documentos sensiveis permanecem no bucket privado e sao expostos apenas por fluxo autenticado/URL assinada.

Separacao de dados:
- Quarentena: conteudo pendente ou reprovado, nunca publico.
- Midia publica: somente itens aprovados para exposicao.
- Documentos privados: nunca expostos em CDN publica.

## Requisitos e Seguranca

Requisitos:
- Terraform >= 1.5.0
- Provider google >= 5.0.0
- Credenciais GCP com permissoes no project_id alvo
- Projeto GCP previamente existente na foundation

Guardrails de seguranca adotados:
- Nao ha criacao de projeto GCP neste repositorio.
- Nao ha permissao roles/owner nem roles/editor.
- Buckets de quarentena e documentos com public_access_prevention = enforced.
- force_destroy = false por padrao.
- Nao ha alteracao automatica de DNS.

## Variaveis Obrigatorias

Variaveis principais por ambiente:
- project_id
- region
- environment
- prefix
- labels
- enable_cdn
- enable_versioning
- enable_lifecycle
- allowed_cors_origins
- cdn_domain
- public_media_bucket_name
- quarantine_bucket_name
- private_documents_bucket_name
- force_destroy

Outras variaveis uteis:
- enable_https
- create_admin_service_account
- grant_api_private_documents_read
- quarantine_retention_days
- private_documents_retention_days
- public_media_noncurrent_retention_days

## Exemplo terraform.tfvars

Exemplo minimo:

project_id   = "vfa-plataforma-dsv-xxxx"
region       = "us-central1"
environment  = "dsv"
prefix       = "viafluvial"

enable_cdn        = true
enable_https      = false
cdn_domain        = ""
enable_versioning = true
enable_lifecycle  = true
force_destroy     = false

allowed_cors_origins = [
  "http://localhost:8080",
  "https://dsv.viafluvial.com.br"
]

labels = {
  repository = "viafluvial-via-fluvial-gcp-acervo-digital"
}

## Backend Remoto (State)

Cada ambiente usa backend GCS parcial em envs/<ambiente>/backend.tf.

Inicializacao recomendada com backend da foundation ja existente:

make init ENV=dsv BACKEND_BUCKET=<bucket-state-existente> BACKEND_PREFIX=acervo-digital-dsv

Se BACKEND_BUCKET nao for informado, o init ocorre sem config de backend remoto para facilitar bootstrap local.

## Comandos de Execucao

Fluxo por ambiente:

1) Inicializar:
make init ENV=dsv BACKEND_BUCKET=<bucket-state-existente> BACKEND_PREFIX=acervo-digital-dsv

2) Validar:
make validate ENV=dsv

3) Planejar:
make plan ENV=dsv

4) Aplicar:
make apply ENV=dsv

5) Consultar outputs:
make output ENV=dsv

Formatacao:
- make fmt

Destroy:
- Bloqueado no Makefile por seguranca (sem destroy no fluxo padrao deste repositorio).

## Runbook Operacional

Para operacao detalhada de PRD (init, apply, outputs, DNS, validacao HTTP/HTTPS e troubleshooting), consulte:

- docs/operacao-acervo-digital-prd.md

## Guia para Integracao do Backend

Para conectar o backend aos artefatos GCP criados (buckets, SA, CDN, outputs, envs e fluxo de aprovacao), consulte:

- docs/integracao-backend-acervo-digital.md

Contrato tecnico completo (campos, tipos, regras de estado, erros e checklist de conformidade):

- docs/contrato-backend-acervo-digital.md

Contrato OpenAPI 3.1 (YAML) para implementacao direta de endpoints backend:

- docs/contrato-backend-acervo-digital.openapi.yaml

## Outputs Entregues para api-acervo-digital

Outputs principais:
- project_id
- region
- public_media_bucket_name
- quarantine_bucket_name
- private_documents_bucket_name
- cdn_base_url
- public_media_backend_bucket_name
- acervo_api_service_account_email
- acervo_admin_service_account_email
- cdn_ip_address

Esses valores podem alimentar configuracoes de ambiente da aplicacao.

## Modelo de .env.example (na aplicacao)

Nao commitar .env real com segredos.

Exemplo sem dados sensiveis:

ACERVO_GCP_PROJECT_ID=
ACERVO_GCP_REGION=
ACERVO_BUCKET_QUARANTINE=
ACERVO_BUCKET_PUBLIC_MEDIA=
ACERVO_BUCKET_PRIVATE_DOCUMENTS=
ACERVO_CDN_BASE_URL=
ACERVO_API_SA_EMAIL=

## Estrutura Logica Recomendada de Objetos

Midias publicas aprovadas:
- owners/{ownerPublicKey}/boats/{boatPublicKey}/accommodations/{ambienteCodigo}/images/original/{mediaPublicKey}
- owners/{ownerPublicKey}/boats/{boatPublicKey}/accommodations/{ambienteCodigo}/images/thumb/{mediaPublicKey}.webp
- owners/{ownerPublicKey}/boats/{boatPublicKey}/accommodations/{ambienteCodigo}/images/card/{mediaPublicKey}.webp
- owners/{ownerPublicKey}/boats/{boatPublicKey}/accommodations/{ambienteCodigo}/images/gallery/{mediaPublicKey}.webp
- owners/{ownerPublicKey}/boats/{boatPublicKey}/accommodations/{ambienteCodigo}/images/banner/{mediaPublicKey}.webp
- owners/{ownerPublicKey}/boats/{boatPublicKey}/accommodations/{ambienteCodigo}/images/slide/{mediaPublicKey}.jpg
- owners/{ownerPublicKey}/boats/{boatPublicKey}/accommodations/{ambienteCodigo}/videos/original/{mediaPublicKey}.mp4
- owners/{ownerPublicKey}/boats/{boatPublicKey}/accommodations/{ambienteCodigo}/videos/thumbnail/{mediaPublicKey}.jpg
- owners/{ownerPublicKey}/boats/{boatPublicKey}/accommodations/{ambienteCodigo}/videos/preview/{mediaPublicKey}.mp4
- owners/{ownerPublicKey}/boats/{boatPublicKey}/accommodations/{ambienteCodigo}/videos/streaming/{mediaPublicKey}/
- marketing/campaigns/{campaignSlug}/images/banner/{mediaPublicKey}.webp
- marketing/campaigns/{campaignSlug}/videos/preview/{mediaPublicKey}.mp4
- site/home/hero/{mediaPublicKey}.webp
- site/destinations/{destinationSlug}/{mediaPublicKey}.webp

Documentos privados:
- owners/{ownerPublicKey}/documents/cadastral/
- owners/{ownerPublicKey}/documents/contracts/
- owners/{ownerPublicKey}/documents/authorizations/
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/registration/
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/licenses/
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/inspections/
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/safety/
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/norms/

## Observacao Importante

Este repositorio foi construindo para nao alterar automaticamente nenhum recurso estrutural da foundation.

Se voce quiser criar um novo projeto GCP dedicado para este dominio (em vez de reaproveitar projeto existente), informe explicitamente:
- environment
- project_id desejado
- folder_id alvo
- billing account

Somente apos sua autorizacao expressa essa alteracao deve ser planejada.
