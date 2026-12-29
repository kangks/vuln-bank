# Training fork: INTENTIONALLY VULNERABLE. Localhost only.
FROM python:3.12-slim@sha256:df5f432ededef71dda688441d1e57f631b2427541ac6cce5cf65da41745d3f76

ENV PYTHONUNBUFFERED=1

# Install PostgreSQL client
RUN apt-get update && apt-get install -y \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Create necessary directories
RUN mkdir -p static/uploads templates

COPY . .

# Ensure uploads directory exists and has proper permissions
RUN useradd --system --no-create-home lab \
    && chown -R lab static/uploads \
    && chmod +x /app/start.sh

USER lab

EXPOSE 5000

HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
  CMD python -c "import sys, urllib.request; base='http://127.0.0.1:5000'; sys.exit(0 if all(urllib.request.urlopen(base + path, timeout=3).getcode() == 200 for path in ('/healthz', '/')) else 1)"

CMD ["./start.sh"]
