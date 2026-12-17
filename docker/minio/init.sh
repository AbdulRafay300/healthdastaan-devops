#!/bin/sh
set -eu
umask 077

# Suppress CLI errors that could include command arguments containing credentials.
if ! {
  export MC_HOST_hd="http://$(cat /run/secrets/minio_root_user):$(cat /run/secrets/minio_root_password)@hd-devops-minio:9000"
  mc mb --ignore-existing hd/hd-devops-docs &&
  mc admin policy create hd hd-devops-docs /opt/hd/policy.json &&
  mc admin user add hd "$(cat /run/secrets/s3_user)" "$(cat /run/secrets/s3_password)" &&
  mc admin policy attach hd hd-devops-docs --user "$(cat /run/secrets/s3_user)"
} >/tmp/minio-init.log 2>&1; then
  echo 'MinIO bucket or restricted account initialization failed.' >&2
  exit 1
fi
rm -f /tmp/minio-init.log
echo 'Private MinIO bucket and restricted storage account are ready.'
