# Dockerfile oficial do Acolhe CAPS (compatível com Docker local e Google Cloud Run)
# Inclui Node.js 22 + Python 3 dentro do container: não exige Node nem Python instalados no computador!
FROM node:22-bookworm-slim

# Instala Python 3 (biblioteca padrão: sqlite3 e urllib) para os scripts de carga e atualização online
RUN apt-get update && apt-get install -y --no-install-recommends python3 ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copia os arquivos do projeto
COPY package.json README.md ./
COPY db ./db
COPY data ./data
COPY docs ./docs
COPY scripts ./scripts
COPY server ./server
COPY public ./public

# Garante que o banco SQLite (data/acolhe.db) e o HTML autônomo estejam gerados com os dados reais
RUN python3 scripts/carga_real.py carregar-amostra && python3 scripts/gerar_html_autonomo.py

ENV PORT=3000
EXPOSE 3000

# Para ativar a atualização online automática das APIs (IBGE + CNES) ao iniciar o container,
# basta passar a variável de ambiente ATUALIZAR_ONLINE=1.
CMD ["node", "server/server.js"]
