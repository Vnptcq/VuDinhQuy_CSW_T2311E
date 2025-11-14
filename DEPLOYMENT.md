# Deployment Guide

This guide covers deploying the FPT Employee Management System to Azure using Terraform.

## Prerequisites

1. **Azure Account** with active subscription
2. **Azure CLI** installed and logged in
3. **Terraform** (>= 1.0) installed
4. **Docker** installed
5. **Git** (optional, for cloning)

## Quick Deployment

### Step 1: Prepare Environment

```bash
# Login to Azure
az login

# Set your subscription
az account set --subscription <your-subscription-id>

# Verify
az account show
```

### Step 2: Configure Terraform Variables

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:
```hcl
location            = "eastus"        # Your preferred Azure region
environment         = "prod"          # or "dev", "staging"
app_name            = "fpt-employee"
postgres_admin_login = "fptadmin"     # PostgreSQL admin username
container_image     = ""              # Leave empty to use ACR
```

### Step 3: Initialize Terraform

```bash
terraform init
```

### Step 4: Review Deployment Plan

```bash
terraform plan
```

Review the plan to see what resources will be created.

### Step 5: Deploy Infrastructure

```bash
terraform apply
```

Type `yes` when prompted. This will create:
- Resource Group
- Virtual Network and Subnets
- PostgreSQL Flexible Server
- Azure Container Registry
- Container Apps Environment
- Container App
- Key Vault
- Application Insights
- Log Analytics Workspace

### Step 6: Build and Push Docker Image

After infrastructure is created, get the ACR name:

```bash
ACR_NAME=$(terraform output -raw container_registry_login_server | cut -d'.' -f1)
echo $ACR_NAME
```

Build and push the image:

```bash
# Build image
docker build -t fpt-employee:latest -f Dockerfile .

# Login to ACR
az acr login --name $ACR_NAME

# Tag and push
docker tag fpt-employee:latest $ACR_NAME.azurecr.io/fpt-employee:latest
docker push $ACR_NAME.azurecr.io/fpt-employee:latest
```

Or use the script:
```bash
ACR_NAME=$ACR_NAME ./scripts/build-and-push.sh
```

### Step 7: Get Application URL

```bash
terraform output container_app_url
```

Open the URL in your browser to access the application!

## Automated Deployment Script

Use the provided script for end-to-end deployment:

```bash
# From project root
./scripts/deploy-to-azure.sh
```

The script will:
1. Check prerequisites
2. Build Docker image
3. Push to ACR (if configured)
4. Initialize Terraform
5. Plan and apply infrastructure

## Architecture Overview

```
Internet
   │
   ▼
[Azure Container Apps]
   │
   ├── Container App (Spring Boot)
   │      │
   │      └── VNet Integration
   │             │
   │             ├── Container Apps Subnet
   │             │
   │             └── PostgreSQL Subnet
   │                    │
   │                    └── PostgreSQL Flexible Server
   │                           │
   │                           └── Private Endpoint
   │
   └── Supporting Services:
          ├── Azure Container Registry
          ├── Azure Key Vault
          ├── Application Insights
          └── Log Analytics
```

## Updating the Application

### Method 1: Update Container Image

1. Build new image:
   ```bash
   docker build -t fpt-employee:v1.1.0 -f Dockerfile .
   ```

2. Push to ACR:
   ```bash
   az acr login --name <acr-name>
   docker tag fpt-employee:v1.1.0 <acr-name>.azurecr.io/fpt-employee:v1.1.0
   docker push <acr-name>.azurecr.io/fpt-employee:v1.1.0
   ```

3. Update Container App:
   ```bash
   az containerapp update \
     --name <container-app-name> \
     --resource-group <resource-group> \
     --image <acr-name>.azurecr.io/fpt-employee:v1.1.0
   ```

### Method 2: Update via Terraform

1. Update `container_image` in `terraform.tfvars`
2. Run `terraform apply`

## Monitoring

### View Application Logs

```bash
az containerapp logs show \
  --name <container-app-name> \
  --resource-group <resource-group> \
  --follow
```

### Application Insights

1. Go to Azure Portal
2. Navigate to Application Insights resource
3. View metrics, logs, and performance data

### Database Metrics

1. Go to Azure Portal
2. Navigate to PostgreSQL Flexible Server
3. View performance metrics and connection statistics

## Scaling

### Auto-scaling (Container Apps)

Container Apps automatically scale based on:
- CPU usage
- Memory usage
- HTTP requests

Current configuration: 1-3 replicas

To adjust:
1. Edit `terraform/container_apps.tf`
2. Update `min_replicas` and `max_replicas`
3. Run `terraform apply`

### Manual Scaling

```bash
az containerapp update \
  --name <container-app-name> \
  --resource-group <resource-group> \
  --min-replicas 2 \
  --max-replicas 5
```

### Database Scaling

To upgrade PostgreSQL:
1. Edit `terraform/postgresql.tf`
2. Change `sku_name` (e.g., `GP_Standard_D2s_v3`)
3. Run `terraform apply`

## Troubleshooting

### Container App Not Starting

1. **Check logs**:
   ```bash
   az containerapp logs show --name <app-name> --resource-group <rg> --follow
   ```

2. **Check revision status**:
   ```bash
   az containerapp revision list --name <app-name> --resource-group <rg>
   ```

3. **Verify image exists**:
   ```bash
   az acr repository list --name <acr-name>
   ```

### Database Connection Issues

1. **Verify PostgreSQL is running**:
   ```bash
   az postgres flexible-server show --name <server-name> --resource-group <rg>
   ```

2. **Check firewall rules**:
   ```bash
   az postgres flexible-server firewall-rule list --name <server-name> --resource-group <rg>
   ```

3. **Verify VNet integration**:
   - Check Container App VNet integration
   - Verify private DNS zone
   - Check subnet delegation

### Image Pull Errors

1. **Verify ACR credentials**:
   ```bash
   az acr credential show --name <acr-name>
   ```

2. **Check Container App registry configuration**:
   ```bash
   az containerapp show --name <app-name> --resource-group <rg> --query "properties.template.containers[0].image"
   ```

## Security

### Key Vault Access

Secrets are stored in Key Vault:
- PostgreSQL password
- PostgreSQL admin username
- Container registry password

To view secrets:
```bash
az keyvault secret show --vault-name <vault-name> --name postgres-password
```

### Network Security

- PostgreSQL uses private endpoint (no public IP)
- VNet integration for Container Apps
- Private DNS zones for internal resolution
- SSL/TLS for database connections

## Cost Management

### Estimated Monthly Costs

- Container Apps: ~$30-50
- PostgreSQL (B1ms): ~$30-40
- Container Registry (Basic): ~$5
- Key Vault: ~$0.15
- Application Insights: ~$2-5
- Log Analytics: ~$2-5
- **Total**: ~$70-100/month

### Cost Optimization Tips

1. **Use dev/staging environments** for testing
2. **Scale down** during off-hours
3. **Use lower SKUs** for non-production
4. **Monitor usage** in Azure Cost Management
5. **Set up budgets** and alerts

## Cleanup

To destroy all resources:

```bash
cd terraform
terraform destroy
```

**⚠️ Warning**: This will delete all resources including the database and all data!

## Production Checklist

Before deploying to production:

- [ ] Review and update all Terraform variables
- [ ] Upgrade PostgreSQL to General Purpose SKU
- [ ] Enable zone redundancy for high availability
- [ ] Increase backup retention to 30+ days
- [ ] Configure auto-scaling rules
- [ ] Set up alerting for critical errors
- [ ] Enable Application Insights Profiler
- [ ] Configure WAF (Web Application Firewall)
- [ ] Review security settings
- [ ] Set up monitoring dashboards
- [ ] Document runbooks
- [ ] Test disaster recovery procedures
- [ ] Set up CI/CD pipeline
- [ ] Configure backup and restore procedures

## Support and Resources

- **Azure Documentation**: https://docs.microsoft.com/azure
- **Terraform Azure Provider**: https://registry.terraform.io/providers/hashicorp/azurerm
- **Container Apps Docs**: https://docs.microsoft.com/azure/container-apps
- **PostgreSQL Flexible Server**: https://docs.microsoft.com/azure/postgresql/flexible-server

## Next Steps

1. Set up CI/CD pipeline (GitHub Actions, Azure DevOps)
2. Configure custom domain
3. Set up SSL certificates
4. Implement monitoring alerts
5. Create backup and restore procedures
6. Document operational procedures

