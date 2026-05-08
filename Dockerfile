# Aurelia Selenium test runner — Python 3.12 + Chromium + ChromeDriver
FROM python:3.12-slim

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

# Chromium + matching ChromeDriver (Debian package keeps them in sync)
RUN apt-get update && apt-get install -y --no-install-recommends \
        chromium \
        chromium-driver \
        ca-certificates \
        curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /tests

# Install Python deps first for better layer caching
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip \
 && pip install --no-cache-dir -r requirements.txt

# Test code
COPY conftest.py ./
COPY tests/ ./tests/

# Default target — overridden by Jenkins to point at the deployed container
ENV BASE_URL=http://127.0.0.1:5000

# JUnit XML + self-contained HTML for Jenkins to publish
CMD ["pytest", "-v", "tests/", \
     "--junitxml=/tests/results.xml", \
     "--html=/tests/report.html", \
     "--self-contained-html"]
