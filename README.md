# Azure Function (HTTP Trigger) Deployment with Terraform (Free Tier)

This project demonstrates how to deploy a Python Azure Function (HTTP Trigger) using Terraform, targeting the Azure free tier.

## Prerequisites

- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli)
- [Terraform](https://www.terraform.io/downloads.html)
- An [Azure account](https://azure.microsoft.com/free/) (free tier eligible)
- Python 3.11 (for local function development)

## Project Structure

- `terraform/` — Terraform configuration for Azure resources
- `function_app/` — Python Azure Function (HTTP Trigger)

## Steps to Deploy

### 1. Authenticate with Azure
```
az login
```

### 2. Initialize Terraform
```
cd terraform
terraform init
```

### 3. Apply Terraform Configuration
```
terraform apply
```
- Review the plan and type `yes` to confirm.

### 4. Build and Deploy the Function Code

1. Zip the function code:
   ```
   cd ../function_app
   zip -r function.zip .
   ```
2. Upload the zip to the Function App:
   ```
   az functionapp deployment source config-zip \
     --resource-group free-tier-func-rg \
     --name <function_app_name_from_terraform_output> \
     --src function.zip
   ```

### 5. Test the Function
- Get the function URL from the Terraform output or Azure Portal.
- Send a request:
  ```
  curl "https://<function_app_default_hostname>/api/<function_name>?name=Azure"
  ```

## Cost Notes
- All resources use free/consumption tier SKUs (Y1 for Functions, LRS for Storage).
- This setup is eligible for the Azure free tier, but always monitor your Azure usage.

## Clean Up
To avoid charges, destroy the resources when done:
```
cd terraform
terraform destroy
```
