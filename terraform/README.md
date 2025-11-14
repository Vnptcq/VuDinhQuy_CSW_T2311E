# Terraform Configuration for Azure Deployment

This directory contains Terraform configurations to deploy the FPT Employee Management System to Azure.

## Architecture

The infrastructure includes:
- **Azure Container Apps**: Hosts the Spring Boot application
- **Azure Database for PostgreSQL Flexible Server**: Database with private endpoint
- **Azure Container Registry**: Stores Docker images
- **Azure Key Vault**: Manages secrets securely
- **Azure Virtual Network**: Network isolation and security
- **Application Insights**: Application monitoring
- **Log Analytics Workspace**: Centralized logging

## Prerequisites

1. **Azure CLI** installed and configured
   ```bash
   az login
   az account set --subscription <your-subscription-id>
   ```

2. **Terraform** installed (>= 1.0)
   ```bash
   terraform version
   ```

3. **Docker** installed (for building images)

## Quick Start

### 1. Configure Variables

Copy the example variables file and update with your values:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:
```hcl
location            = "eastus"
environment         = "prod"
app_name            = "fpt-employee"
postgres_admin_login = "fptadmin"
container_image     = "" # Leave empty to use ACR
```

### 2. Build and Push Docker Image

First, build and push your Docker image to Azure Container Registry:

```bash
# Set your ACR name (will be created by Terraform, or use existing)
export ACR_NAME="acrfptemployee123456"  # Replace with your ACR name
export IMAGE_TAG="latest"

# Build image
docker build -t fpt-employee:latest -f ../Dockerfile ..

# Login to ACR (after it's created)
az acr login --name $ACR_NAME

# Tag and push
docker tag fpt-employee:latest $ACR_NAME.azurecr.io/fpt-employee:latest
docker push $ACR_NAME.azurecr.io/fpt-employee:latest
```

Or use the provided script:
```bash
ACR_NAME=your-acr-name ./scripts/build-and-push.sh
```

### 3. Initialize Terraform

```bash
cd terraform
terraform init
```

### 4. Review Deployment Plan

```bash
terraform plan
```

### 5. Deploy Infrastructure

```bash
terraform apply
```

When prompted, type `yes` to confirm.

### 6. Get Application URL

After deployment, get the application URL:

```bash
terraform output container_app_url
```

## Deployment Process

### Option 1: Manual Deployment

1. Build Docker image locally
2. Create ACR (or use existing)
3. Push image to ACR
4. Update `container_image` variable in `terraform.tfvars`
5. Run `terraform apply`

### Option 2: Using Deployment Script

```bash
# From project root
./scripts/deploy-to-azure.sh
```

## File Structure

```
terraform/
├── main.tf                    # Main configuration and providers
├── variables.tf               # Variable definitions
├── terraform.tfvars.example   # Example variables (copy to terraform.tfvars)
├── resource_group.tf          # Resource group
├── network.tf                 # Virtual network and subnets
├── key_vault.tf              # Key Vault and secrets
├── postgresql.tf             # PostgreSQL database
├── container_registry.tf     # Azure Container Registry
├── container_apps.tf         # Container Apps environment and app
├── app_insights.tf           # Application Insights
├── outputs.tf                # Output values
└── README.md                 # This file
```

## Important Notes

### Database Connection

The PostgreSQL server uses a private endpoint within the VNet. The Container App connects to it via:
- Private DNS zone for name resolution
- VNet integration
- SSL/TLS encryption

### Secrets Management

All sensitive data (passwords, usernames) are stored in Azure Key Vault and referenced in Container Apps as secrets (not environment variables).

### Container Image

If `container_image` variable is empty, Terraform will use the ACR created by this configuration. Otherwise, specify the full image path:
```
myregistry.azurecr.io/fpt-employee:latest
```

## Outputs

After deployment, Terraform outputs:
- `container_app_url`: Application URL
- `container_registry_login_server`: ACR login server
- `postgres_server_fqdn`: PostgreSQL server FQDN
- `key_vault_name`: Key Vault name
- `application_insights_instrumentation_key`: App Insights key

## Updating the Application

1. Build new Docker image:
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

Or update the image in `container_apps.tf` and run `terraform apply`.

## Scaling

### Container Apps

Auto-scaling is configured (1-3 replicas). To adjust:
- Edit `container_apps.tf`
- Update `min_replicas` and `max_replicas`
- Run `terraform apply`

### Database

To upgrade PostgreSQL SKU:
- Edit `postgresql.tf`
- Change `sku_name` (e.g., `GP_Standard_D2s_v3` for General Purpose)
- Run `terraform apply`

## Monitoring

- **Application Insights**: View in Azure Portal
- **Container Apps Logs**: View in Log Analytics Workspace
- **Database Metrics**: View in Azure Portal

## Troubleshooting

### Container App not starting

1. Check logs:
   ```bash
   az containerapp logs show \
     --name <app-name> \
     --resource-group <resource-group> \
     --follow
   ```

2. Verify database connection:
   - Check PostgreSQL server is running
   - Verify VNet integration
   - Check private DNS zone

### Database connection issues

1. Verify private endpoint is configured
2. Check firewall rules
3. Verify VNet integration in Container Apps

### Image pull errors

1. Verify ACR credentials
2. Check image exists in ACR:
   ```bash
   az acr repository list --name <acr-name>
   ```

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will delete all resources including the database and all data!

## Cost Estimation

Approximate monthly costs (East US region):
- Container Apps: ~$30-50 (1 replica, minimal traffic)
- PostgreSQL Flexible Server (B1ms): ~$30-40
- Container Registry (Basic): ~$5
- Key Vault: ~$0.15
- Application Insights: ~$2-5 (based on data)
- Log Analytics: ~$2-5 (based on data)
- Virtual Network: Free
- **Total**: ~$70-100/month (varies by usage)

## Security Best Practices

1. **Enable Key Vault purge protection** for production
2. **Use managed identities** instead of admin credentials
3. **Enable Azure AD authentication** for PostgreSQL
4. **Configure network security groups** for additional security
5. **Enable diagnostic settings** for all resources
6. **Use Azure Policy** to enforce compliance

## Production Recommendations

1. Upgrade to **General Purpose** PostgreSQL SKU
2. Enable **zone redundancy** for high availability
3. Increase **backup retention** to 30+ days
4. Configure **auto-scaling rules** based on metrics
5. Set up **alerting** for critical errors
6. Enable **Application Insights Profiler**
7. Configure **WAF** (Web Application Firewall)
8. Use **Azure Front Door** for global distribution
9. Implement **backup and disaster recovery** strategy
10. Enable **Azure Security Center** recommendations

## Support

For issues or questions:
1. Check Azure Portal for resource status
2. Review Terraform state: `terraform show`
3. Check application logs
4. Review Azure documentation

