FROM python:3.12-alpine3.23@sha256:545c16f72456e1861ce634f615cb3ec858099c4e989a441f9b1a9345d3361752 AS base

# Apply current Alpine security updates in the shared base for build and runtime.
RUN apk upgrade --no-cache

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:${PATH}" \
    PORT=8000

WORKDIR /app

FROM base AS dependencies
COPY requirements.txt pyproject.toml ./
RUN python -m venv /opt/venv \
    && /opt/venv/bin/python -m pip install --no-cache-dir -r requirements.txt \
    && /opt/venv/bin/python -m pip check

FROM dependencies AS test
COPY requirements-test.txt ./
RUN python -m pip install --no-cache-dir -r requirements-test.txt && python -m pip check
COPY app/ ./app/
COPY tests/ ./tests/
COPY ruff.toml ./
# CI can run lint and tests in this target with its test dependencies.

FROM base AS runtime
RUN addgroup --system --gid 10001 appgroup \
    && adduser --system --uid 10001 --ingroup appgroup appuser
COPY --from=dependencies /opt/venv /opt/venv
COPY app/ ./app/
USER 10001:10001
EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health', timeout=3)" || exit 1

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
