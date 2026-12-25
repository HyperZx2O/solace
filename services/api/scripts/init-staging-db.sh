#!/usr/bin/env bash
# Staging bootstrap, run once by the postgres container (docker-entrypoint-initdb.d).
# Mirrors init-dev-db.sql: creates the restricted runtime role Solace_app so the
# append-only grants are enforceable at the database level. Password comes from
# SOLACE_APP_PASSWORD (compose env), never a committed literal.
set -euo pipefail

: "${SOLACE_APP_PASSWORD:?set SOLACE_APP_PASSWORD}"
: "${POSTGRES_DB:?set POSTGRES_DB}"

psql -v ON_ERROR_STOP=1 -v app_pw="$SOLACE_APP_PASSWORD" <<SQL
DO \$\$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'Solace_app') THEN
    EXECUTE format('CREATE ROLE "Solace_app" LOGIN PASSWORD %L NOSUPERUSER NOCREATEDB NOCREATEROLE', :'app_pw');
  END IF;
END
\$\$;
SQL

psql -v ON_ERROR_STOP=1 -d "$POSTGRES_DB" <<SQL
GRANT CONNECT ON DATABASE "$POSTGRES_DB" TO "Solace_app";
GRANT USAGE ON SCHEMA public TO "Solace_app";
SQL
