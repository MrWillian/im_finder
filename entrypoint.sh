#!/bin/bash
set -e

# Esperar PostgreSQL ficar disponível
if [ -n "${DATABASE_HOST}" ]; then
  echo "Aguardando PostgreSQL em ${DATABASE_HOST}:${DATABASE_PORT:-5432}..."
  until pg_isready -h "${DATABASE_HOST}" -p "${DATABASE_PORT:-5432}" -U "${DATABASE_USERNAME:-postgres}" 2>/dev/null; do
    sleep 2
  done
  echo "PostgreSQL está pronto."
fi

# Instalar dependências se o diretório estiver montado (desenvolvimento)
if [ -f Gemfile ]; then
  bundle check || bundle install
fi
if [ -f package.json ]; then
  yarn install --check-files 2>/dev/null || yarn install
fi

# Criar banco e rodar migrações quando fizer sentido (development/test)
if [ -z "${SKIP_DB_PREPARE}" ]; then
  bin/rails db:prepare 2>/dev/null || true
fi

exec "$@"
