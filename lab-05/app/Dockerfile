FROM python:3.12-slim AS builder
WORKDIR /build
COPY requirements.txt .
RUN python -m pip install --no-cache-dir --prefix=/install -r requirements.txt

FROM python:3.12-slim AS runtime
RUN python -m pip uninstall -y pip \
    && useradd --create-home --uid 10001 app
COPY --from=builder /install/ /usr/local/
WORKDIR /app
COPY --chown=app:app app.py .

ARG GIT_SHA=unknown
ENV GIT_SHA=${GIT_SHA} \
    PORT=8080 \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

USER app
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=3s --start-period=40s \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/health', timeout=2).close()"
CMD ["python", "app.py"]
