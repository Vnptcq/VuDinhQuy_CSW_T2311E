#!/bin/bash

# Script to build Docker image and push to Azure Container Registry
set -e

# Configuration
ACR_NAME="${ACR_NAME:-}"
APP_NAME="fpt-employee"
IMAGE_TAG="${IMAGE_TAG:-latest}"

if [ -z "$ACR_NAME" ]; then
    echo "❌ Error: ACR_NAME environment variable is not set"
    echo "Usage: ACR_NAME=myregistry IMAGE_TAG=v1.0.0 ./scripts/build-and-push.sh"
    exit 1
fi

echo "🔨 Building Docker image..."
docker build -t ${APP_NAME}:${IMAGE_TAG} -f Dockerfile .

echo "🔐 Logging into Azure Container Registry..."
az acr login --name ${ACR_NAME}

echo "🏷️  Tagging image..."
FULL_IMAGE_NAME="${ACR_NAME}.azurecr.io/${APP_NAME}:${IMAGE_TAG}"
docker tag ${APP_NAME}:${IMAGE_TAG} ${FULL_IMAGE_NAME}

echo "📤 Pushing image to ACR..."
docker push ${FULL_IMAGE_NAME}

echo "✅ Image pushed successfully: ${FULL_IMAGE_NAME}"

