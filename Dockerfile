# ------------------------------------------------------------
# PagaJá One-Page — imagem de produção
# Servidor web: Nginx (Alpine) — leve, rápido e com baixo custo
# ------------------------------------------------------------
FROM nginx:1.27-alpine

LABEL org.opencontainers.image.title="pagaja-onepage" \
      org.opencontainers.image.description="One-page da PagaJá publicada na AWS EC2 via CI/CD (LAB11 DevOps)"

# Rótulo da instância exibido no rodapé da página.
# Pode ser sobrescrito no "docker run -e INSTANCE_LABEL=..."
ENV INSTANCE_LABEL="web-srv-01"

# Configuração do Nginx (cache, compressão, endpoint /health)
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf

# Script executado na inicialização do container:
# injeta o INSTANCE_LABEL dentro do index.html
COPY docker/40-instance-label.sh /docker-entrypoint.d/40-instance-label.sh
RUN chmod +x /docker-entrypoint.d/40-instance-label.sh

# Conteúdo do site
COPY site/ /usr/share/nginx/html/

EXPOSE 80

# Verificação de saúde usada pelo Docker e pelo pipeline
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1/health || exit 1
