#!/bin/sh
set -eu

secret() {
  if [ -f "/run/secrets/$2" ]; then
    export "$1=$(cat "/run/secrets/$2")"
  fi
}

if [ -f /run/secrets/pg_app ]; then
  password=$(cat /run/secrets/pg_app)
  export DATABASE_URL_APP="postgresql://healthdastaan_app:${password}@hd-devops-postgres:5432/hd_devops?schema=public"
  export DATABASE_URL="$DATABASE_URL_APP"
  unset password
fi

secret JWT_ACCESS_SECRET jwt_access
secret JWT_REFRESH_SECRET jwt_refresh
secret CNIC_HMAC_SECRET cnic_hmac
secret CNIC_ENCRYPTION_KEY cnic_key
secret S3_ACCESS_KEY_ID s3_user
secret S3_SECRET_ACCESS_KEY s3_password
secret PAYMENT_WEBHOOK_SECRET payment_webhook

exec "$@"
