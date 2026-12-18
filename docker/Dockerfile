FROM busybox:1.37.0-musl@sha256:ab3c17bffe320906cb217e1ef8d840a2c188a4a133b53216f6f10acb6360981d AS tools

FROM golang:1.27.3-alpine3.23@sha256:5d5113301ffcac84e2bfb20c42648803fecaea6789c89bb9b66884e18cbb30a7 AS mc-build
RUN apk add --no-cache coreutils git
ENV GOTOOLCHAIN=local
WORKDIR /src
RUN git init \
    && git remote add origin https://github.com/minio/mc.git \
    && git fetch --depth 1 origin 77f82e18b5401a65958f1619df6ebb994634bd88 \
    && git checkout --detach FETCH_HEAD
RUN go get \
      github.com/klauspost/compress@v1.20.2 \
      github.com/prometheus/prometheus@v0.311.3 \
      golang.org/x/crypto@v0.60.0 \
      golang.org/x/net@v0.64.0 \
      golang.org/x/text@v0.44.0 \
      google.golang.org/grpc@v1.83.2 \
    && go mod tidy \
    && go test ./... \
    && mkdir -p /out \
    && CGO_ENABLED=0 go build -trimpath -ldflags='-s -w' -o /out/mc .

FROM postgres:16-trixie@sha256:a58e0deb74f7f4e9241cabc21dc18b9ba9d1e6d311fe099edbfd52fc8692c811 AS postgres-base

FROM postgres-base AS pgvector-build
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential ca-certificates git postgresql-server-dev-16 \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /tmp/pgvector
RUN git init \
    && git remote add origin https://github.com/pgvector/pgvector.git \
    && git fetch --depth 1 origin 5ffa949c3f286ec8fe3b37ec4c17dd24d2522afc \
    && git checkout --detach FETCH_HEAD \
    && make \
    && make install

FROM postgres-base AS postgres
USER root
RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/*
COPY --from=pgvector-build /usr/lib/postgresql/16/lib/vector.so /usr/lib/postgresql/16/lib/vector.so
COPY --from=pgvector-build /usr/share/postgresql/16/extension/ /usr/share/postgresql/16/extension/
COPY --chmod=0755 postgres/10-devops-roles.sh /docker-entrypoint-initdb.d/
USER postgres

FROM cgr.dev/chainguard/minio@sha256:f6ecf956e424c4c2e1fc441a1066a49bf6fc941712572799185bc9670a595990 AS minio
USER 0
COPY --from=tools /bin/busybox /usr/local/bin/busybox
RUN ["/usr/local/bin/busybox", "install", "-d", "-o", "65532", "-g", "65532", "/data"]
USER 65532:65532

FROM tools AS minio-init
COPY --from=mc-build /out/mc /bin/mc
COPY minio/init.sh minio/policy.json /opt/hd/
ENV HOME=/tmp MC_CONFIG_DIR=/tmp/mc
USER 65532:65532
ENTRYPOINT ["sh", "/opt/hd/init.sh"]

# HAPI FHIR 8.12.2 release; digest-pinned after the December 2026 upstream release.
FROM hapiproject/hapi:latest@sha256:08afec00897a5813b165ff2e8b03ca075986493518bd7a279b9f7c0b89de152f AS fhir
USER 0
COPY --from=tools /bin/busybox /usr/local/bin/busybox
RUN ["/usr/local/bin/busybox", "install", "-d", "-o", "65532", "-g", "65532", "/data"]
USER 65532:65532

FROM nginxinc/nginx-unprivileged:1.28.1-alpine3.23@sha256:4655ddff4704d6b6c85f5a5862b5d0840941fcc95a4f4668f04b1d6f85858e7c AS gateway
USER root
RUN apk upgrade --no-cache
COPY gateway/default.conf /etc/nginx/conf.d/default.conf
USER 101:101
HEALTHCHECK --interval=10s --timeout=3s --retries=6 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/gateway-healthz || exit 1
