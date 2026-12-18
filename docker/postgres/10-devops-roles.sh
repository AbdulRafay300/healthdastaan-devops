#!/usr/bin/env bash
set -euo pipefail
export HD_APP_PASSWORD="$(cat /run/secrets/pg_app)"
export HD_MIGRATION_PASSWORD="$(cat /run/secrets/pg_migrate)"

psql -X --set ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname hd_devops <<'SQL'
\getenv app_password HD_APP_PASSWORD
\getenv migration_password HD_MIGRATION_PASSWORD
CREATE ROLE healthdastaan_app LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS PASSWORD :'app_password';
CREATE ROLE hd_devops_migrate LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS PASSWORD :'migration_password';
REVOKE ALL ON DATABASE hd_devops FROM PUBLIC;
GRANT CONNECT ON DATABASE hd_devops TO healthdastaan_app;
ALTER DATABASE hd_devops OWNER TO hd_devops_migrate;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO healthdastaan_app;
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
SQL
