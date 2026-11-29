#!/bin/bash
# User data da instância EC2 (Amazon Linux 2023)
# Instala o Docker na criação da máquina e já publica a página.
# Depois disso, cada push na main atualiza o container via GitHub Actions.
dnf update -y
dnf install -y docker git
systemctl enable --now docker
usermod -aG docker ec2-user

# Primeira publicação (Fase 1): clona o repositório público e sobe o container
cd /opt
git clone https://github.com/felipenovais-tech/pagaja-onepage-aws.git app || true
cd app
docker build -t pagaja-onepage:local .
docker run -d --name pagaja-web --restart unless-stopped -p 80:80 \
  -e INSTANCE_LABEL="EC2-PagaJa-web-01" pagaja-onepage:local
