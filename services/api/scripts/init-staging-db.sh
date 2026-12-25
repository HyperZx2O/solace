#!/usr/bin/env bash
# Staging bootstrap, run once by the postgres container (docker-entrypoint-initdb.d)
# or manually against a fresh cluster. Creates the restricted runtime role
# Solace_app so append-only grants are enforceable at the database level.
# Password comes from SOLACE_APP_PASSWORD (compose env), never a literal.
# Connection settings come from the standard PG* env vars.
set -euo pipefail

: "${SOLACE_APP_PASSWORD:?set SOLACE_APP_PASSWORD}"
: "${POSTGRES_DB:?set POSTGRES_DB}"

# The postgres entrypoint sources this file without PGUSER set; default to
# the bootstrap superuser so psql connects as the right role in-container.
export PGUSER="${PGUSER:-${POSTGRES_USER:-Solace}}"
export PGDATABASE="${PGDATABASE:-$POSTGRES_DB}"

# \gexec executes the SELECT output as SQL only when the role is missing, so
# re-running against an existing cluster is a no-op. (psql -v vars are NOT
# interpolated inside $$...$$ bodies — hence this form.)
psql -v ON_ERROR_STOP=1 -v app_pw="$SOLACE_APP_PASSWORD" <<'SQL'
SELECT format('CREATE ROLE "Solace_app" LOGIN PASSWORD %L NOSUPERUSER NOCREATEDB NOCREATEROLE', :'app_pw')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'Solace_app') \gexec
SQL

psql -v ON_ERROR_STOP=1 -d "$POSTGRES_DB" <<SQL
GRANT CONNECT ON DATABASE "$POSTGRES_DB" TO "Solace_app";
GRANT USAGE ON SCHEMA public TO "Solace_app";
SQL
