SHELL := /bin/bash

ifneq ("$(wildcard $(CURDIR)/credentials/sa.json)","")
export GOOGLE_APPLICATION_CREDENTIALS ?= $(CURDIR)/credentials/sa.json
endif

ENV ?= dsv
TF ?= terraform
ENV_DIR := envs/$(ENV)
BACKEND_PREFIX ?= acervo-digital-$(ENV)

VALID_ENVS := dsv hml prd

.PHONY: help check-env check-tools fmt init validate plan apply output plan-json show clean destroy

help:
	@echo "Uso: make <alvo> ENV=<dsv|hml|prd> [BACKEND_BUCKET=...] [BACKEND_PREFIX=...]"
	@echo ""
	@echo "Alvos:"
	@echo "  fmt        - Formata todos os arquivos Terraform"
	@echo "  init       - Inicializa backend/providers do ambiente"
	@echo "  validate   - Valida configuracao Terraform"
	@echo "  plan       - Gera plano terraform"
	@echo "  apply      - Aplica plano terraform gerado"
	@echo "  output     - Mostra outputs"
	@echo "  plan-json  - Exporta JSON do plano"
	@echo "  show       - Mostra o plano salvo"
	@echo "  clean      - Limpa artefatos locais de plano"
	@echo "  destroy    - Bloqueado neste repositorio"
	@echo ""
	@echo "Exemplo: make plan ENV=dsv BACKEND_BUCKET=viafluvial-tfstate-dsv"

check-env:
	@if [[ ! " $(VALID_ENVS) " =~ " $(ENV) " ]]; then \
		echo "ENV invalido: $(ENV). Use dsv, hml ou prd."; \
		exit 1; \
	fi
	@if [[ ! -d "$(ENV_DIR)" ]]; then \
		echo "Diretorio nao encontrado: $(ENV_DIR)"; \
		exit 1; \
	fi

check-tools:
	@command -v $(TF) >/dev/null 2>&1 || { echo "Terraform nao encontrado no PATH"; exit 1; }

fmt: check-tools
	@$(TF) fmt -recursive

init: check-env check-tools
	@if [[ -n "$(BACKEND_BUCKET)" ]]; then \
		$(TF) -chdir=$(ENV_DIR) init -upgrade \
			-backend-config="bucket=$(BACKEND_BUCKET)" \
			-backend-config="prefix=$(BACKEND_PREFIX)"; \
	else \
		echo "BACKEND_BUCKET nao informado. Inicializando com backend parcial (local ate configurar bucket)."; \
		$(TF) -chdir=$(ENV_DIR) init -upgrade; \
	fi

validate: check-env check-tools
	@$(TF) -chdir=$(ENV_DIR) validate

plan: check-env check-tools
	@$(TF) -chdir=$(ENV_DIR) plan -var-file=terraform.tfvars -out=tfplan

apply: check-env check-tools
	@$(TF) -chdir=$(ENV_DIR) apply tfplan

output: check-env check-tools
	@$(TF) -chdir=$(ENV_DIR) output

plan-json: check-env check-tools
	@$(TF) -chdir=$(ENV_DIR) show -json tfplan > tfplan.json
	@echo "Arquivo gerado: $(ENV_DIR)/tfplan.json"

show: check-env check-tools
	@$(TF) -chdir=$(ENV_DIR) show tfplan

clean: check-env
	@rm -f $(ENV_DIR)/tfplan $(ENV_DIR)/tfplan.json
	@echo "Artefatos removidos de $(ENV_DIR)"

destroy: check-env check-tools
	@echo "Destroy desabilitado neste repositorio para evitar exclusao acidental de recursos."
	@echo "Se precisar executar destroy, faca manualmente com autorizacao explicita fora do fluxo padrao."
	@exit 1
