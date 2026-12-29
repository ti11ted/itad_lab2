FROM ghcr.io/astral-sh/uv:0.11.26 AS uv
FROM apache/airflow:2.10.5-python3.12

COPY --from=uv /uv /uvx /bin/

USER airflow
WORKDIR /opt/airflow/project

COPY --chown=airflow:root pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project

ENV PATH="/opt/airflow/project/.venv/bin:${PATH}"


# DuckDB httpfs extension for SeaweedFS / S3.
# Compatible with DuckDB 1.2.0 on linux_amd64_gcc4.

USER root

ADD https://extensions.duckdb.org/v1.2.0/linux_amd64_gcc4/httpfs.duckdb_extension.gz /tmp/httpfs.duckdb_extension.gz

RUN mkdir -p /home/airflow/.duckdb/extensions/v1.2.0/linux_amd64_gcc4 && \
    python -c "import gzip, shutil; shutil.copyfileobj(gzip.open('/tmp/httpfs.duckdb_extension.gz', 'rb'), open('/home/airflow/.duckdb/extensions/v1.2.0/linux_amd64_gcc4/httpfs.duckdb_extension', 'wb'))" && \
    chown -R 50000:0 /home/airflow/.duckdb && \
    rm /tmp/httpfs.duckdb_extension.gz

USER 50000:0
