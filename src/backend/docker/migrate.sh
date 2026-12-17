#!/bin/sh
set -eu

# The Docker migration job has no configurable database destination.
password=$(cat /run/secrets/pg_migrate)
export DATABASE_URL="postgresql://hd_devops_migrate:${password}@hd-devops-postgres:5432/hd_devops?schema=public"
export DATABASE_URL_UNPOOLED="$DATABASE_URL"
export PGPASSWORD="$password"
unset password

node ./node_modules/prisma/build/index.js migrate deploy
psql -X -v ON_ERROR_STOP=1 -h hd-devops-postgres -U hd_devops_migrate -d hd_devops -f ./grant-runtime.sql
unset PGPASSWORD
node ./seed-local.cjs
