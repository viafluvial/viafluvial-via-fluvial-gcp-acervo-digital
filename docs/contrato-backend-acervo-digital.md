# Contrato Completo de Integracao do Backend com Artefatos GCP

Este documento define o contrato tecnico completo para o backend integrar com os artefatos de infraestrutura do Acervo Digital no GCP.

Objetivo:
- padronizar configuracao por ambiente
- padronizar estrutura de objetos no Cloud Storage
- padronizar fluxo de upload, aprovacao e publicacao
- padronizar acesso a documentos privados
- reduzir ambiguidade entre backend, infra e frontend

## 1. Escopo do contrato

Este contrato cobre:
- configuracao de ambiente consumida pela API
- estados de ciclo de vida da midia
- convencao de chaves (object keys)
- regras de publicacao em CDN
- regras para documentos privados
- eventos de auditoria recomendados
- codigos de erro recomendados

Este contrato nao cobre:
- schema de banco da aplicacao
- regras de negocio de dominio fora do acervo
- detalhes internos de processamento de imagem/video

## 2. Artefatos GCP provisionados

### 2.1 Buckets

1. Quarentena
- padrao: viafluvial-acervo-digital-quarantine-<env>
- uso: upload inicial e itens pendentes de aprovacao
- acesso: privado

2. Midia publica
- padrao: viafluvial-acervo-digital-public-media-<env>
- uso: apenas objetos aprovados para consumo publico
- acesso: publico via CDN/LB

3. Documentos privados
- padrao: viafluvial-acervo-digital-private-documents-<env>
- uso: documentos sensiveis
- acesso: privado, sem entrega via CDN

### 2.2 CDN/LB

- backend bucket apontando para o bucket de midia publica
- cloud cdn habilitada
- ip global para entrega
- dominio por ambiente quando habilitado

### 2.3 Service Accounts

- sa-acervo-api-<env>
- sa-acervo-admin-<env>

## 3. Mapeamento por ambiente

| Campo | DSV | HML | PRD |
|---|---|---|---|
| project_id | vfa-plataforma-dsv-xxxx | vfa-plataforma-hml-xxxx | vfa-plataforma-prd-k0ru |
| region | us-central1 | us-central1 | us-central1 |
| bucket_quarantine | viafluvial-acervo-digital-quarantine-dsv | viafluvial-acervo-digital-quarantine-hml | viafluvial-acervo-digital-quarantine-prd |
| bucket_public_media | viafluvial-acervo-digital-public-media-dsv | viafluvial-acervo-digital-public-media-hml | viafluvial-acervo-digital-public-media-prd |
| bucket_private_documents | viafluvial-acervo-digital-private-documents-dsv | viafluvial-acervo-digital-private-documents-hml | viafluvial-acervo-digital-private-documents-prd |
| cdn_base_url | http://<cdn-global-ip-dsv> | https://cdn-hml.viafluvial.com.br | https://cdn.viafluvial.com.br |
| sa_api_email | sa-acervo-api-dsv@vfa-plataforma-dsv-xxxx.iam.gserviceaccount.com | sa-acervo-api-hml@vfa-plataforma-hml-xxxx.iam.gserviceaccount.com | sa-acervo-api-prd@vfa-plataforma-prd-k0ru.iam.gserviceaccount.com |
| sa_admin_email | sa-acervo-admin-dsv@vfa-plataforma-dsv-xxxx.iam.gserviceaccount.com | sa-acervo-admin-hml@vfa-plataforma-hml-xxxx.iam.gserviceaccount.com | sa-acervo-admin-prd@vfa-plataforma-prd-k0ru.iam.gserviceaccount.com |

## 4. Contrato de configuracao da API

### 4.1 Campos obrigatorios

| Variavel | Tipo | Obrigatorio | Regra |
|---|---|---|---|
| ACERVO_GCP_PROJECT_ID | string | sim | id do projeto GCP |
| ACERVO_GCP_REGION | string | sim | regiao principal do projeto |
| ACERVO_BUCKET_QUARANTINE | string | sim | nome do bucket de quarentena |
| ACERVO_BUCKET_PUBLIC_MEDIA | string | sim | nome do bucket de midia publica |
| ACERVO_BUCKET_PRIVATE_DOCUMENTS | string | sim | nome do bucket de documentos privados |
| ACERVO_CDN_BASE_URL | string(url) | sim | base URL de entrega publica |
| ACERVO_API_SA_EMAIL | string(email) | sim | SA usada pela API |
| ACERVO_ADMIN_SA_EMAIL | string(email) | sim | SA usada por rotinas administrativas |

### 4.2 Exemplo de objeto de configuracao

```json
{
  "gcp": {
    "projectId": "vfa-plataforma-prd-k0ru",
    "region": "us-central1"
  },
  "buckets": {
    "quarantine": "viafluvial-acervo-digital-quarantine-prd",
    "publicMedia": "viafluvial-acervo-digital-public-media-prd",
    "privateDocuments": "viafluvial-acervo-digital-private-documents-prd"
  },
  "cdn": {
    "baseUrl": "https://cdn.viafluvial.com.br"
  },
  "serviceAccounts": {
    "api": "sa-acervo-api-prd@vfa-plataforma-prd-k0ru.iam.gserviceaccount.com",
    "admin": "sa-acervo-admin-prd@vfa-plataforma-prd-k0ru.iam.gserviceaccount.com"
  }
}
```

## 5. Contrato de ciclo de vida da midia

### 5.1 Estados permitidos

- PENDING
- APPROVED
- REJECTED
- ARCHIVED

### 5.2 Transicoes permitidas

- PENDING -> APPROVED
- PENDING -> REJECTED
- APPROVED -> ARCHIVED
- REJECTED -> ARCHIVED

Transicoes proibidas:
- APPROVED -> PENDING
- REJECTED -> PENDING
- ARCHIVED -> qualquer outro estado

### 5.3 Regras por transicao

1. PENDING -> APPROVED
- copiar ou mover objeto de quarentena para bucket publico
- gerar derivados (thumb/card/gallery/banner/slide) quando aplicavel
- registrar approvedBy, approvedAt e motivo opcional

2. PENDING -> REJECTED
- manter objeto em quarentena para trilha ou excluir por politica
- registrar rejectedBy, rejectedAt e motivo obrigatorio

3. APPROVED -> ARCHIVED
- retirar referencia de exibicao da aplicacao
- manter historico de auditoria

## 6. Contrato de object key (Storage)

### 6.1 Midia publica aprovada

Padrao principal:
- owners/{ownerPublicKey}/boats/{boatPublicKey}/accommodations/{ambienteCodigo}/{mediaType}/{variant}/{mediaPublicKey}.{ext}

mediaType permitido:
- images
- videos

variant permitido para images:
- original
- thumb
- card
- gallery
- banner
- slide

variant permitido para videos:
- original
- thumbnail
- preview
- streaming

Exemplos:
- owners/ow_abc/boats/bt_123/accommodations/master/images/card/md_789.webp
- owners/ow_abc/boats/bt_123/accommodations/master/videos/preview/vd_789.mp4

### 6.2 Marketing e site

- marketing/campaigns/{campaignSlug}/images/banner/{mediaPublicKey}.webp
- marketing/campaigns/{campaignSlug}/videos/preview/{mediaPublicKey}.mp4
- site/home/hero/{mediaPublicKey}.webp
- site/destinations/{destinationSlug}/{mediaPublicKey}.webp

### 6.3 Documentos privados

- owners/{ownerPublicKey}/documents/cadastral/{documentPublicKey}.{ext}
- owners/{ownerPublicKey}/documents/contracts/{documentPublicKey}.{ext}
- owners/{ownerPublicKey}/documents/authorizations/{documentPublicKey}.{ext}
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/registration/{documentPublicKey}.{ext}
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/licenses/{documentPublicKey}.{ext}
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/inspections/{documentPublicKey}.{ext}
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/safety/{documentPublicKey}.{ext}
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/norms/{documentPublicKey}.{ext}

## 7. Contrato de metadados minimos por objeto

Metadados recomendados no Storage object metadata:
- ownerPublicKey
- boatPublicKey
- mediaPublicKey ou documentPublicKey
- sourceEnv
- uploadedBy
- uploadedAt (ISO-8601)
- checksumSha256
- contentType
- domainContext (accommodation, marketing, site, documents)
- workflowStatus (PENDING, APPROVED, REJECTED, ARCHIVED)

## 8. Contrato de URL publica e privada

### 8.1 URL publica

Regra:
- URL final deve sempre usar ACERVO_CDN_BASE_URL

Formula:
- {ACERVO_CDN_BASE_URL}/{publicObjectKey}

Exemplo:
- https://cdn.viafluvial.com.br/owners/ow_abc/boats/bt_123/accommodations/master/images/card/md_789.webp

### 8.2 URL privada

Regra:
- nao expor URL direta de bucket privado
- backend deve gerar signed URL com expiracao curta

Recomendacao:
- expirar em 5 a 15 minutos
- escopo estrito por objeto
- registrar quem solicitou

## 9. Contrato de operacoes backend

### 9.1 Operacoes minimas esperadas

1. uploadToQuarantine
- entrada: arquivo + contexto de dominio
- saida: mediaPublicKey/documentPublicKey + storageKey + status PENDING

2. approveMedia
- entrada: mediaPublicKey + approvedBy
- saida: status APPROVED + publicObjectKey + publicUrl

3. rejectMedia
- entrada: mediaPublicKey + rejectedBy + reason
- saida: status REJECTED

4. generatePrivateSignedUrl
- entrada: documentPublicKey + requester
- saida: signedUrl + expiresAt

5. deleteOrArchiveMedia
- entrada: mediaPublicKey + actor
- saida: status ARCHIVED

### 9.2 Exemplo de payload de aprovacao

```json
{
  "mediaPublicKey": "md_789",
  "ownerPublicKey": "ow_abc",
  "boatPublicKey": "bt_123",
  "ambienteCodigo": "master",
  "approvedBy": "usr_admin_01",
  "reason": "conteudo validado"
}
```

### 9.3 Exemplo de resposta de aprovacao

```json
{
  "mediaPublicKey": "md_789",
  "status": "APPROVED",
  "bucket": "viafluvial-acervo-digital-public-media-prd",
  "publicObjectKey": "owners/ow_abc/boats/bt_123/accommodations/master/images/card/md_789.webp",
  "publicUrl": "https://cdn.viafluvial.com.br/owners/ow_abc/boats/bt_123/accommodations/master/images/card/md_789.webp",
  "approvedAt": "2026-07-13T14:03:00Z",
  "approvedBy": "usr_admin_01"
}
```

## 10. Contrato de erros

Codigos recomendados:

| Codigo | HTTP | Causa |
|---|---|---|
| ACERVO_CONFIG_MISSING | 500 | variavel de ambiente obrigatoria ausente |
| ACERVO_BUCKET_ACCESS_DENIED | 403 | SA sem permissao no bucket alvo |
| ACERVO_OBJECT_NOT_FOUND | 404 | objeto nao encontrado |
| ACERVO_INVALID_STATE_TRANSITION | 409 | transicao de estado invalida |
| ACERVO_CDN_URL_BUILD_ERROR | 500 | falha ao montar URL publica |
| ACERVO_SIGNED_URL_ERROR | 500 | falha ao gerar signed URL |
| ACERVO_INVALID_CONTENT_TYPE | 415 | content type nao permitido |
| ACERVO_VALIDATION_ERROR | 422 | payload invalido |

## 11. Contrato de auditoria e observabilidade

Campos minimos de log por operacao:
- traceId
- operation
- actor
- objectKey
- bucket
- statusBefore
- statusAfter
- outcome (SUCCESS ou FAILURE)
- errorCode (quando existir)
- timestamp

Eventos que devem existir:
- MEDIA_UPLOADED_TO_QUARANTINE
- MEDIA_APPROVED
- MEDIA_REJECTED
- MEDIA_ARCHIVED
- PRIVATE_DOCUMENT_SIGNED_URL_ISSUED

## 12. Regras de seguranca obrigatorias

- nao usar CPF/CNPJ em bucket, object key, URL ou metadado publico
- nao publicar documentos privados em bucket publico
- nao usar owner/editor para runtime da aplicacao
- nao permitir upload direto de cliente externo para bucket publico
- limitar signed URL a menor duracao possivel

## 13. Checklist de conformidade do backend

1. Configuracao carregada e validada no startup da API
2. Buckets corretos por ambiente
3. Fluxo de estado implementado com validacao de transicao
4. Public URL sempre construida com ACERVO_CDN_BASE_URL
5. Documentos privados somente via signed URL
6. Auditoria completa em upload, aprovacao, rejeicao e leitura privada
7. Tratamento de erros padronizado com codigos deste contrato

## 14. Fontes de verdade deste contrato

- outputs do Terraform por ambiente
- exemplos de variaveis em envs/dsv/.env.example
- exemplos de variaveis em envs/hml/.env.example
- exemplos de variaveis em envs/prd/.env.example
- guia operacional: docs/operacao-acervo-digital-prd.md
- guia geral de integracao: docs/integracao-backend-acervo-digital.md
