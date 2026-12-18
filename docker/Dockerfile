FROM busybox:1.37.0-musl@sha256:ab3c17bffe320906cb217e1ef8d840a2c188a4a133b53216f6f10acb6360981d AS tools

FROM golang:1.27.5-alpine3.24@sha256:73ccbb50bd7aee45389a12248d61e76f144a841429551fd6208201b535b09868 AS mc-build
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

FROM postgres:16-alpine3.23@sha256:9cd3f3bf488bc5b8baa92709d87b7dfd903e6f479bddc87052ffc34adcedfa06 AS postgres-base

FROM golang:1.27.5-alpine3.24@sha256:73ccbb50bd7aee45389a12248d61e76f144a841429551fd6208201b535b09868 AS gosu-build
RUN apk add --no-cache git
WORKDIR /src/gosu
RUN git init \
    && git remote add origin https://github.com/tianon/gosu.git \
    && git fetch --depth 1 origin 29b939aa5bd4dc588af765b8248f6e39150d2565 \
    && git checkout --detach FETCH_HEAD \
    && mkdir -p /out \
    && CGO_ENABLED=0 go build -trimpath -buildvcs=false -ldflags='-s -w' -o /out/gosu .

FROM postgres-base AS pgvector-build
USER root
RUN apk add --no-cache build-base ca-certificates git
WORKDIR /tmp/pgvector
RUN git init \
    && git remote add origin https://github.com/pgvector/pgvector.git \
    && git fetch --depth 1 origin 5ffa949c3f286ec8fe3b37ec4c17dd24d2522afc \
    && git checkout --detach FETCH_HEAD \
    && make with_llvm=no \
    && make install with_llvm=no

FROM postgres-base AS postgres
USER root
# Keep the identity used by the existing restricted Helm StatefulSet.
RUN apk upgrade --no-cache \
    && sed -i 's/^postgres:x:70:70:/postgres:x:999:999:/' /etc/passwd \
    && sed -i 's/^postgres:x:70:/postgres:x:999:/' /etc/group \
    && test "$(id -u postgres):$(id -g postgres)" = 999:999 \
    && chown postgres:postgres /var/lib/postgresql "$PGDATA" /var/run/postgresql
COPY --from=gosu-build /out/gosu /usr/local/bin/gosu
COPY --from=pgvector-build /usr/local/lib/postgresql/vector.so /usr/local/lib/postgresql/vector.so
COPY --from=pgvector-build /usr/local/share/postgresql/extension/ /usr/local/share/postgresql/extension/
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

# Rebuild the same HAPI FHIR starter source release with compatible dependency pins.
FROM maven:3.9.12-eclipse-temurin-17@sha256:a0603aab698040d9c94259f379ec0487da1678560748d6c7508483034033c53d AS fhir-build
WORKDIR /src/fhir
RUN git init \
    && git remote add origin https://github.com/hapifhir/hapi-fhir-jpaserver-starter.git \
    && git fetch --depth 1 origin f92bae7270959181d4a9cb04b997a9bf7d7d02fc \
    && git checkout --detach FETCH_HEAD \
    && mvn -B -ntp -Pboot -DskipTests -DskipITs \
      -Dtomcat_embed_version=11.0.30 -Dgraphql_java_version=24.5 \
      package spring-boot:repackage

FROM eclipse-temurin:21-jre-alpine@sha256:5d7689f47d670aca766b9503a70bccc2d73b4eb9221ae8f714ae958313c4ce70 AS fhir
WORKDIR /app
RUN apk upgrade --no-cache \
    && install -d -o 65532 -g 65532 /data
COPY --from=tools /bin/busybox /usr/local/bin/busybox
COPY --from=fhir-build /src/fhir/target/ROOT.war /app/main.war
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["java", "--class-path", "/app/main.war", "-Dloader.path=main.war!/WEB-INF/classes/,main.war!/WEB-INF/,/app/extra-classes", "org.springframework.boot.loader.launch.PropertiesLauncher"]

FROM nginxinc/nginx-unprivileged:1.30.1-alpine3.23@sha256:acc3239879a65d9e3d250b21847ec3f34f33367017394d22830242af15cf1cb0 AS gateway
USER root
RUN apk upgrade --no-cache
COPY gateway/default.conf /etc/nginx/conf.d/default.conf
USER 101:101
HEALTHCHECK --interval=10s --timeout=3s --retries=6 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/gateway-healthz || exit 1
