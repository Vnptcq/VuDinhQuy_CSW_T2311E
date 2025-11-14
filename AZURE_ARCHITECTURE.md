# Azure Architecture for FPT Employee Management System

## Architecture Overview

This document describes the Azure architecture for hosting the FPT Employee Management System backend.

```
┌─────────────────────────────────────────────────────────────┐
│                     Internet Users                           │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│              Azure Container Apps Environment                │
│  ┌──────────────────────────────────────────────────────┐  │
│  │         Container App (FPT Employee Backend)         │  │
│  │  - Auto-scaling (1-3 replicas)                        │  │
│  │  - Health checks (liveness/readiness)                 │  │
│  │  - HTTPS endpoint                                     │  │
│  └──────────────────┬───────────────────────────────────┘  │
└─────────────────────┼──────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────┐
│              Azure Virtual Network (10.0.0.0/16)            │
│  ┌──────────────────────┐  ┌─────────────────────────────┐ │
│  │  Container Apps      │  │  PostgreSQL Flexible       │ │
│  │  Subnet (10.0.2.0/24)│  │  Server Subnet (10.0.1.0/24)│ │
│  └──────────────────────┘  └─────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────┐
│         Azure Database for PostgreSQL Flexible Server       │
│  - Private endpoint (VNet integration)                      │
│  - SSL/TLS encryption                                       │
│  - Automated backups (7 days retention)                     │
│  - Database: fpt_staff                                      │
└─────────────────────────────────────────────────────────────┘

Supporting Services:
┌──────────────────┐  ┌──────────────────┐  ┌──────────────┐
│ Azure Container  │  │  Azure Key Vault │  │ App Insights │
│    Registry      │  │  (Secrets Mgmt)  │  │ (Monitoring) │
└──────────────────┘  └──────────────────┘  └──────────────┘
```

## Components

### 1. **Azure Container Apps**
- **Purpose**: Hosts the Spring Boot application
- **Features**:
  - Auto-scaling (1-3 replicas based on load)
  - Built-in load balancing
  - HTTPS by default
  - Health checks (liveness and readiness probes)
  - Environment variable and secret management
  - Integration with Azure Container Registry

### 2. **Azure Database for PostgreSQL Flexible Server**
- **Purpose**: Persistent data storage
- **Features**:
  - Private endpoint (VNet integration for security)
  - SSL/TLS encryption
  - Automated backups (7 days retention)
  - Burstable SKU (B_Standard_B1ms) - can be upgraded
  - Private DNS zone for internal resolution

### 3. **Azure Virtual Network**
- **Purpose**: Network isolation and security
- **Subnets**:
  - Container Apps subnet (10.0.2.0/24)
  - PostgreSQL subnet (10.0.1.0/24) with delegation

### 4. **Azure Container Registry (ACR)**
- **Purpose**: Store and manage Docker container images
- **Features**:
  - Basic SKU (can be upgraded to Standard/Premium)
  - Admin credentials enabled
  - Integration with Container Apps

### 5. **Azure Key Vault**
- **Purpose**: Secure storage of secrets
- **Stores**:
  - PostgreSQL admin password
  - PostgreSQL admin username
  - Container registry credentials

### 6. **Application Insights**
- **Purpose**: Application monitoring and diagnostics
- **Features**:
  - Performance monitoring
  - Error tracking
  - Custom metrics
  - Log analytics

### 7. **Log Analytics Workspace**
- **Purpose**: Centralized logging for Container Apps
- **Features**:
  - 30-day retention
  - PerGB2018 pricing tier

## Security Features

1. **Network Security**:
   - Private endpoints for PostgreSQL
   - VNet integration for Container Apps
   - No public IP for database

2. **Secrets Management**:
   - All sensitive data stored in Key Vault
   - Secrets referenced in Container Apps (not exposed in environment)

3. **Encryption**:
   - SSL/TLS for database connections
   - HTTPS for application endpoints

4. **Access Control**:
   - Private DNS zones for internal resolution
   - Network isolation via subnets

## Scalability

- **Horizontal Scaling**: Container Apps can scale from 1 to 3 replicas automatically
- **Database Scaling**: PostgreSQL Flexible Server can be upgraded to higher SKUs
- **Auto-scaling**: Based on CPU/memory metrics (configurable)

## High Availability

- **Container Apps**: Multiple replicas provide redundancy
- **Database**: Can be configured with zone redundancy (requires higher SKU)
- **Backups**: Automated daily backups with 7-day retention

## Cost Optimization

1. **Container Apps**: Pay only for active replicas
2. **PostgreSQL**: Burstable SKU for development/testing (upgrade for production)
3. **ACR**: Basic SKU for small teams
4. **Log Analytics**: PerGB pricing based on data ingested

## Deployment Process

1. **Build Docker Image**: 
   ```bash
   docker build -t fpt-employee:latest .
   ```

2. **Push to ACR**:
   ```bash
   az acr login --name <acr-name>
   docker tag fpt-employee:latest <acr-name>.azurecr.io/fpt-employee:latest
   docker push <acr-name>.azurecr.io/fpt-employee:latest
   ```

3. **Deploy Infrastructure**:
   ```bash
   cd terraform
   terraform init
   terraform plan
   terraform apply
   ```

## Monitoring

- **Application Insights**: Track application performance, errors, and custom metrics
- **Container Apps Logs**: View application logs in Log Analytics Workspace
- **Database Metrics**: Monitor via Azure Portal

## Disaster Recovery

- **Database Backups**: Automated daily backups with 7-day retention
- **Infrastructure as Code**: Terraform allows quick recreation of infrastructure
- **Container Images**: Stored in ACR for quick redeployment

## Production Recommendations

1. **Upgrade Database SKU**: Use General Purpose or Memory Optimized for production
2. **Enable Zone Redundancy**: For high availability
3. **Increase Backup Retention**: 30+ days for production
4. **Enable ACR Geo-replication**: For multi-region deployments
5. **Configure Auto-scaling Rules**: Based on custom metrics
6. **Set up Alerting**: For critical errors and performance issues
7. **Enable Application Insights Profiler**: For performance analysis
8. **Configure WAF**: Web Application Firewall for additional security

## Network Architecture Details

```
Internet
   │
   ▼
[Azure Front Door / Application Gateway] (Optional - for additional security)
   │
   ▼
[Container Apps Environment]
   │
   ├── [Container App - FPT Employee Backend]
   │      │
   │      ├── Health Check: /api/employees
   │      ├── Port: 8080
   │      └── Replicas: 1-3
   │
   └── [VNet Integration]
          │
          ├── Subnet: Container Apps (10.0.2.0/24)
          │
          └── Subnet: PostgreSQL (10.0.1.0/24)
                 │
                 └── [PostgreSQL Flexible Server]
                        │
                        └── Private Endpoint
                               │
                               └── Database: fpt_staff
```

## Environment Variables

The Container App uses the following environment variables:

- `SPRING_DATASOURCE_URL`: JDBC connection string to PostgreSQL
- `SPRING_DATASOURCE_USERNAME`: PostgreSQL admin username (from Key Vault)
- `SPRING_DATASOURCE_PASSWORD`: PostgreSQL password (from Key Vault)
- `SPRING_JPA_HIBERNATE_DDL_AUTO`: Set to "update"
- `SPRING_PROFILES_ACTIVE`: Environment name (dev/staging/prod)

## Next Steps

1. Review and customize `terraform/variables.tf` for your requirements
2. Update `terraform/terraform.tfvars` with your values
3. Run `terraform init` and `terraform plan`
4. Review the plan and apply with `terraform apply`
5. Get the application URL from Terraform outputs
6. Test the application endpoints

