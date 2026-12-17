FROM busybox:1.37.0-musl@sha256:ab3c17bffe320906cb217e1ef8d840a2c188a4a133b53216f6f10acb6360981d AS tools

FROM pgvector/pgvector:pg16@sha256:e6d8e5e37ceb25639628e11ca011b90ff6f2b7beb9c2698b2575f3b0038a4c30 AS postgres
COPY --chmod=0755 postgres/10-devops-roles.sh /docker-entrypoint-initdb.d/

FROM cgr.dev/chainguard/minio@sha256:f6ecf956e424c4c2e1fc441a1066a49bf6fc941712572799185bc9670a595990 AS minio
USER 0
COPY --from=tools /bin/busybox /usr/local/bin/busybox
RUN ["/usr/local/bin/busybox", "install", "-d", "-o", "65532", "-g", "65532", "/data"]
USER 65532:65532

FROM tools AS minio-init
ADD --checksum=sha256:01f866e9c5f9b87c2b09116fa5d7c06695b106242d829a8bb32990c00312e891 https://github.com/minio/mc/releases/download/RELEASE.2025-08-13T08-35-41Z/mc.linux-amd64.RELEASE.2025-08-13T08-35-41Z /bin/mc
RUN chmod 0755 /bin/mc
COPY minio/init.sh minio/policy.json /opt/hd/
ENV HOME=/tmp MC_CONFIG_DIR=/tmp/mc
USER 65532:65532
ENTRYPOINT ["sh", "/opt/hd/init.sh"]

FROM hapiproject/hapi@sha256:c5e53fb34bf39958c336837795f504673103f212e179ced14c8f7b96b585a182 AS fhir
USER 0
COPY --from=tools /bin/busybox /usr/local/bin/busybox
RUN ["/usr/local/bin/busybox", "install", "-d", "-o", "65532", "-g", "65532", "/data"]
USER 65532:65532

FROM nginxinc/nginx-unprivileged:1.28.0-alpine@sha256:c97ff0bf7cbae369953c6da1232ec14ad9f971d66360c5698db0856a4cd657a0 AS gateway
COPY gateway/default.conf /etc/nginx/conf.d/default.conf
USER 101:101
HEALTHCHECK --interval=10s --timeout=3s --retries=6 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/gateway-healthz || exit 1
