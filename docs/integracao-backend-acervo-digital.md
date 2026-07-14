# Guia de Integracao do Backend com o Acervo Digital no GCP

Este documento descreve o que foi implementado na infraestrutura do Acervo Digital e como o backend deve se conectar aos artefatos criados no Google Cloud.

## 1. Objetivo do que foi implementado

A infraestrutura foi criada para suportar o fluxo:

Upload -> Quarentena -> Aprovacao administrativa -> Publicacao -> Entrega por CDN

Com separacao clara entre:

- Midia pendente de aprovacao (quarentena, privada)
- Midia aprovada para consumo publico (bucket publico + CDN)
- Documentos sensiveis (bucket privado, sem exposicao publica)

## 2. Estrutura implementada no repositorio

- envs/dsv
- envs/hml
- envs/prd
- modules/storage
- modules/iam
- modules/cdn
- docs/operacao-acervo-digital-prd.md

## 3. Artefatos GCP criados

### 3.1 Buckets

1) Bucket de quarentena
- Finalidade: receber arquivos enviados e ainda nao aprovados
- Nome padrao: viafluvial-acervo-digital-quarantine-<env>
- Regras: privado, uniform bucket-level access ativo, public access prevention enforced

2) Bucket de midia publica aprovada
- Finalidade: armazenar somente midia aprovada para publicacao
- Nome padrao: viafluvial-acervo-digital-public-media-<env>
- Regras: preparado para CDN, CORS configuravel por ambiente

3) Bucket de documentos privados
- Finalidade: armazenar documentos sensiveis de owner e barco
- Nome padrao: viafluvial-acervo-digital-private-documents-<env>
- Regras: privado, sem exposicao em CDN, public access prevention enforced

### 3.2 CDN e Load Balancer

- Backend bucket apontando para o bucket de midia publica
- Cloud CDN habilitada
- HTTPS Load Balancer com certificado gerenciado quando dominio definido
- IP global reservado para entrega da CDN

No ambiente PRD, o dominio configurado e:
- cdn.viafluvial.com.br

### 3.3 Service Accounts

1) SA da API
- Nome: sa-acervo-api-<env>
- Uso: upload controlado, leitura de metadados, acesso ao bucket publico conforme politica

2) SA administrativa
- Nome: sa-acervo-admin-<env>
- Uso: aprovacao/reprovacao e operacoes de administracao de objetos

### 3.4 APIs habilitadas

- storage.googleapis.com
- logging.googleapis.com
- monitoring.googleapis.com
- compute.googleapis.com (quando CDN habilitada)

## 4. Outputs Terraform que o backend deve consumir

Outputs disponiveis por ambiente:

- project_id
- region
- quarantine_bucket_name
- public_media_bucket_name
- private_documents_bucket_name
- cdn_base_url
- cdn_ip_address
- public_media_backend_bucket_name
- acervo_api_service_account_email
- acervo_admin_service_account_email

Esses outputs devem alimentar as configuracoes do backend em cada ambiente.

## 5. Contrato de configuracao para o backend

Arquivo de referencia por ambiente:

- envs/dsv/.env.example
- envs/hml/.env.example
- envs/prd/.env.example

Variaveis esperadas pela aplicacao backend:

- ACERVO_GCP_PROJECT_ID
- ACERVO_GCP_REGION
- ACERVO_BUCKET_QUARANTINE
- ACERVO_BUCKET_PUBLIC_MEDIA
- ACERVO_BUCKET_PRIVATE_DOCUMENTS
- ACERVO_CDN_BASE_URL
- ACERVO_API_SA_EMAIL
- ACERVO_ADMIN_SA_EMAIL

## 6. Fluxo recomendado de integracao backend

### 6.1 Upload para quarentena

1) Backend recebe upload do cliente
2) Backend grava no bucket de quarentena
3) Backend grava metadados no banco da aplicacao com status PENDING

Recomendacao:
- Gravar sempre com metadata util (ownerPublicKey, boatPublicKey, tipo de midia, data, versao)

### 6.2 Aprovacao administrativa

1) Area administrativa lista itens pendentes
2) Admin aprova ou reprova
3) Em caso de aprovacao, backend move/copia o objeto para o bucket publico em estrutura padronizada
4) Em caso de reprova, manter em quarentena para trilha ou excluir conforme regra operacional

### 6.3 Publicacao e entrega

1) Midia aprovada passa a ser acessada pelo caminho no bucket publico
2) URL final para consumo externo deve usar ACERVO_CDN_BASE_URL

Exemplo de formacao de URL publica:

ACERVO_CDN_BASE_URL + /owners/{ownerPublicKey}/boats/{boatPublicKey}/accommodations/{ambienteCodigo}/images/card/{mediaPublicKey}.webp

### 6.4 Documentos privados

- Nunca publicar via CDN
- Acesso via fluxo autenticado do backend
- Quando necessario, gerar URL assinada com expiracao curta

## 7. Estrutura logica de objetos para o backend

### 7.1 Midia publica aprovada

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

### 7.2 Documentos privados

- owners/{ownerPublicKey}/documents/cadastral/
- owners/{ownerPublicKey}/documents/contracts/
- owners/{ownerPublicKey}/documents/authorizations/
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/registration/
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/licenses/
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/inspections/
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/safety/
- owners/{ownerPublicKey}/boats/{boatPublicKey}/documents/norms/

## 8. Regras de seguranca que o backend deve respeitar

- Nao usar CPF/CNPJ em nomes publicos de objetos, buckets ou URLs
- Nao expor links diretos de documentos privados
- Nao enviar upload de usuario externo diretamente para bucket publico
- Nao usar roles owner/editor para servicos da aplicacao
- Sempre registrar trilha de aprovacao/reprovacao no banco da aplicacao

## 9. CORS e consumo frontend

- CORS e configurado no bucket de midia publica por ambiente
- O backend nao depende de CORS para comunicacao server-to-server
- Em PRD, manter apenas origins aprovadas de producao quando possivel

## 10. Processo operacional recomendado para o time backend

1) Ler outputs do Terraform do ambiente alvo
2) Atualizar variaveis de ambiente da API
3) Subir backend com SA correta
4) Executar teste de upload para quarentena
5) Executar teste de aprovacao e publicacao
6) Validar acesso publico via CDN
7) Executar teste de documento privado com URL assinada

## 11. Checklist de handoff para inicio da API

- Buckets retornando nos outputs corretos
- SA da API criada e reconhecida no ambiente de execucao
- Dominio CDN resolvendo e HTTPS ativo
- Variaveis do backend preenchidas por ambiente
- Fluxo de aprovacao definido no banco e no backend

## 12. Referencias internas

- Operacao e troubleshooting PRD: docs/operacao-acervo-digital-prd.md
- Variaveis PRD: envs/prd/terraform.tfvars
- Env de PRD para backend: envs/prd/.env.example
- Contrato tecnico completo backend: docs/contrato-backend-acervo-digital.md
- Contrato OpenAPI 3.1 backend: docs/contrato-backend-acervo-digital.openapi.yaml
