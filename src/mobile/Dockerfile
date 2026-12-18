FROM debian:trixie-slim AS flutter
RUN apt-get -o Acquire::Retries=3 update \
    && apt-get -o Acquire::Retries=3 install -y --no-install-recommends ca-certificates curl git unzip xz-utils \
    && rm -rf /var/lib/apt/lists/*

# Linux x86_64 SDK pinned to the version used by the imported Flutter workflow.
RUN curl --fail --location --retry 3 \
      https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.44.8-stable.tar.xz \
      -o /tmp/flutter.tar.xz \
    && echo '672089e001571a9fbb209a495c583580c0c6c73ef98999264ba07fa93ace332d  /tmp/flutter.tar.xz' | sha256sum -c - \
    && tar -xJf /tmp/flutter.tar.xz -C /opt \
    && rm /tmp/flutter.tar.xz \
    && git config --global --add safe.directory /opt/flutter
ENV PATH="/opt/flutter/bin:${PATH}" CI=true FLUTTER_SUPPRESS_ANALYTICS=true
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get --enforce-lockfile
COPY . .
RUN flutter gen-l10n && dart run build_runner build --delete-conflicting-outputs

FROM flutter AS test
CMD ["flutter", "test", "--no-pub"]

FROM flutter AS build
ARG API_BASE_URL=http://localhost:3000/v1
ARG ENV_NAME=dev
RUN flutter build web --release --no-pub --no-web-resources-cdn \
    --dart-define=ENV_NAME=${ENV_NAME} --dart-define=API_BASE_URL=${API_BASE_URL}

FROM nginxinc/nginx-unprivileged:1.28.1-alpine3.23@sha256:4655ddff4704d6b6c85f5a5862b5d0840941fcc95a4f4668f04b1d6f85858e7c
USER root
RUN apk upgrade --no-cache
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web/ /usr/share/nginx/html/
USER 101:101
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=3s --retries=6 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1
