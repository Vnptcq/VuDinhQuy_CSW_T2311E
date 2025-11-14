#!/bin/bash

# Script to build and deploy FPT Employee Management System to Azure
set -e

echo "🚀 Starting Azure deployment process..."

# Configuration
RESOURCE_GROUP=""
LOCATION="eastus"
ACR_NAME=""
APP_NAME="fpt-employee"
IMAGE_TAG="latest"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Azure CLI is installed
if ! command -v az &> /dev/null; then
    echo "❌ Azure CLI is not installed. Please install it first."
    exit 1
fi

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install it first."
    exit 1
fi

# Check if Terraform is installed
if ! command -v terraform &> /dev/null; then
    echo "❌ Terraform is not installed. Please install it first."
    exit 1
fi

# Login to Azure (if not already logged in)
echo -e "${YELLOW}Checking Azure login status...${NC}"
if ! az account show &> /dev/null; then
    echo "Please login to Azure..."
    az login
fi

# Get subscription ID
SUBSCRIPTION_ID=$(az account show --query id -o tsv)
echo -e "${GREEN}Using Azure subscription: ${SUBSCRIPTION_ID}${NC}"

# Build Docker image
echo -e "${YELLOW}Building Docker image...${NC}"
docker build -t ${APP_NAME}:${IMAGE_TAG} -f Dockerfile .

# If ACR_NAME is provided, push to ACR
if [ ! -z "$ACR_NAME" ]; then
    echo -e "${YELLOW}Logging into Azure Container Registry...${NC}"
    az acr login --name ${ACR_NAME}
    
    echo -e "${YELLOW}Tagging and pushing image to ACR...${NC}"
    FULL_IMAGE_NAME="${ACR_NAME}.azurecr.io/${APP_NAME}:${IMAGE_TAG}"
    docker tag ${APP_NAME}:${IMAGE_TAG} ${FULL_IMAGE_NAME}
    docker push ${FULL_IMAGE_NAME}
    
    echo -e "${GREEN}✅ Image pushed to ACR: ${FULL_IMAGE_NAME}${NC}"
else
    echo -e "${YELLOW}⚠️  ACR_NAME not provided. Skipping image push.${NC}"
    echo "You can manually push the image or update the script with ACR_NAME."
fi

# Deploy with Terraform
echo -e "${YELLOW}Deploying infrastructure with Terraform...${NC}"
cd terraform

# Initialize Terraform
terraform init

# Plan deployment
echo -e "${YELLOW}Running Terraform plan...${NC}"
terraform plan \
    -var="container_image=${FULL_IMAGE_NAME:-}" \
    -out=tfplan

# Apply deployment
read -p "Do you want to apply these changes? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Applying Terraform changes...${NC}"
    terraform apply tfplan
    
    echo -e "${GREEN}✅ Deployment completed successfully!${NC}"
    echo ""
    echo "Application URL:"
    terraform output -raw container_app_url
else
    echo "Deployment cancelled."
fi

cd ..

echo -e "${GREEN}🎉 Deployment process completed!${NC}"

