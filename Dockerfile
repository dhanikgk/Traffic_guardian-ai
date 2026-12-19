# Traffic Guardian AI - Docker image
# Build:  docker build -t traffic-guardian-ai .
# Run:    docker run -p 8000:8000 traffic-guardian-ai   (add --env-file .env for a TomTom key)
# Then open http://localhost:8000

FROM python:3.11-slim

WORKDIR /app

# System deps needed by scikit-learn / shap / numpy wheels
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Install Python deps first (better layer caching - only reinstalls
# when requirements.txt actually changes, not on every code edit)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of the app
COPY . .

# Make sure runtime dirs exist (they are not tracked in git)
RUN mkdir -p logs data/processed

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/api/health')"

# .env is NOT baked into the image (see .dockerignore) - pass it at
# `docker run` time with --env-file .env, or use environment variables
# directly (e.g. docker run -e TOMTOM_API_KEY=... )
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
