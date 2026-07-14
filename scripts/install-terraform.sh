#!/usr/bin/env bash
TF_VERSION=1.5.7
ARCH=linux_amd64
URL="https://releases.hashicorp.com/terraform/${TF_VERSION}/terraform_${TF_VERSION}_${ARCH}.zip"
cd /tmp
curl -fL "$URL" -o terraform.zip
unzip -o terraform.zip -d /tmp/terraform_bin >/dev/null
mkdir -p "$HOME/.local/bin"
mv -f /tmp/terraform_bin/terraform "$HOME/.local/bin/terraform"
chmod +x "$HOME/.local/bin/terraform"
export PATH="$HOME/.local/bin:$PATH"
terraform -version
