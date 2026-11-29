# PagaJá · One-Page na AWS com CI/CD

LAB11 – Projeto Cloud (DevOps) · Turma A · **Case 4 – PagaJá (Fintech / Meios de Pagamento)**

Repositório: https://github.com/felipenovais-tech/pagaja-onepage-aws

One-page institucional da PagaJá hospedada em uma instância **Amazon EC2**, empacotada em **Docker** e publicada automaticamente por um pipeline de **CI/CD no GitHub Actions** a cada alteração na branch `main`.

## Arquitetura

```
 Desenvolvedor ──git push──▶ GitHub (repositório)
                                   │
                                   ▼
                       GitHub Actions (ci-cd.yml)
   ┌───────────────┬──────────────────────┬──────────────────────────┐
   │ 1. CI         │ 2. Build & Push      │ 3. Deploy                │
   │ htmlhint      │ docker build         │ SSH na EC2               │
   │ hadolint      │ push → GHCR          │ docker pull + run        │
   │ build + teste │ tags latest + SHA    │ health check público     │
   └───────────────┴──────────────────────┴──────────────────────────┘
                                                      │
                                                      ▼
                         Amazon EC2 (Amazon Linux 2023, t2/t3.micro)
                         Docker ▶ container nginx:alpine ▶ porta 80
                                                      │
                                                      ▼
                                   Usuário: http://<IP-público-da-EC2>
```

## Estrutura

| Caminho | Função |
|---|---|
| `site/index.html` | One-page da PagaJá |
| `Dockerfile` | Imagem nginx:alpine com a página, healthcheck e rótulo da instância |
| `docker/nginx.conf` | Configuração do Nginx (gzip, cabeçalhos de segurança, `/health`) |
| `docker/40-instance-label.sh` | Injeta `INSTANCE_LABEL` no rodapé ao iniciar o container |
| `.github/workflows/ci-cd.yml` | Pipeline de CI/CD |
| `ec2-user-data.sh` | Script de inicialização da EC2 (instala Docker e faz a 1ª publicação) |

## Pipeline (`.github/workflows/ci-cd.yml`)

1. **CI · Validar, construir e testar** – roda em todo push e Pull Request: valida HTML e Dockerfile, constrói a imagem e faz um teste do container (`/health`, conteúdo e rótulo).
2. **CD · Publicar imagem no GHCR** – gera a imagem versionada (`latest` e SHA do commit) no GitHub Container Registry.
3. **CD · Deploy na AWS EC2** – conecta por SSH, baixa a nova imagem, recria o container e verifica a página pelo IP público.

Secrets necessários (Settings → Secrets and variables → Actions):

| Secret | Valor |
|---|---|
| `EC2_HOST` | IP público da instância |
| `EC2_USER` | `ec2-user` |
| `EC2_SSH_KEY` | Conteúdo do arquivo `.pem` do par de chaves |

## Executar localmente

```bash
docker build -t pagaja-onepage .
docker run -d -p 8080:80 -e INSTANCE_LABEL=local pagaja-onepage
# abrir http://localhost:8080
```

## Pilares de arquitetura (AWS Well-Architected)

- **Excelência operacional** – deploy 100% automatizado, versionado por commit e com health check.
- **Segurança** – chave SSH guardada em GitHub Secrets, Security Group só com portas 22 e 80, cabeçalhos de segurança no Nginx.
- **Confiabilidade** – `--restart unless-stopped`, HEALTHCHECK no container, rollback trocando a tag pelo SHA anterior.
- **Eficiência de performance** – imagem Alpine leve, gzip, a mesma imagem testada no CI é a que vai para produção.
- **Otimização de custos** – instância pequena (Free Tier); a imagem Docker permite escalar horizontalmente (Auto Scaling + Load Balancer) apenas quando o acesso aumentar.
