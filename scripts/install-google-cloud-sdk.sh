#!/usr/bin/env bash

# Atualiza pacotes básicos
sudo apt-get update -y
sudo apt-get install -y apt-transport-https ca-certificates gnupg curl

# Adiciona o repositório oficial do Google
curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg \
  | sudo gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg

echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] \
https://packages.cloud.google.com/apt cloud-sdk main" \
| sudo tee /etc/apt/sources.list.d/google-cloud-sdk.list

# Instala o gcloud
sudo apt-get update -y
sudo apt-get install -y google-cloud-sdk
