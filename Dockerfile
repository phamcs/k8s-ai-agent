# Stage 1: Fetch the kubectl binary
FROM alpine:3.20 AS kubectl-fetcher
ARG KUBECTL_VERSION=v1.31.0
RUN apk add --no-cache curl \
    && curl -LO "https://k8s.io{KUBECTL_VERSION}/bin/linux/amd64/kubectl" \
    && chmod +x kubectl

# Stage 2: Build the Python AI + Kubernetes image
FROM python:3.11-slim

# Prevent Python from writing .pyc files and buffering stdout/stderr
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Copy kubectl from the first stage
COPY --from=kubectl-fetcher /kubectl /usr/local/bin/kubectl

# Install Python Kubernetes client and AI libraries
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy your AI script
COPY agent.py .

# Create and switch to a non-root user for Argo security compliance
RUN useradd -m -u 1000 argouser
USER argouser

ENTRYPOINT ["python", "agent.py"]
