# ---------- Stage 1 : build ----------
FROM python:3.13-slim AS build
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# ---------- Stage 2 : runtime ----------
FROM python:3.13-slim
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN apt-get update && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/* \
    && rm -rf /usr/local/lib/python3.13/site-packages/pip* \
              /usr/local/lib/python3.13/ensurepip \
              /usr/local/bin/pip* \
    && useradd -r -u 10001 -s /usr/sbin/nologin appuser

WORKDIR /app
COPY --from=build /install /usr/local
COPY --chown=appuser:appuser main.py .

USER appuser
EXPOSE 4000
CMD ["python", "main.py"]
