
# Configure the Azure Provider
provider "azurerm" {
  features {}
}


# Resource Group (free)
resource "azurerm_resource_group" "function_rg" {
  name     = "free-tier-func-rg"
  location = "West US 2"
}


# Storage Account (Standard/LRS is free tier eligible)
resource "azurerm_storage_account" "function_sa" {
  name                     = "fretiersafunc${random_id.storage.hex}"
  resource_group_name      = azurerm_resource_group.function_rg.name
  location                 = azurerm_resource_group.function_rg.location
  account_tier             = "Standard" # Free tier eligible
  account_replication_type = "LRS"      # Free tier eligible
  min_tls_version          = "TLS1_2"
}

resource "random_id" "storage" {
  byte_length = 4
}


# App Service Plan (Y1 = Consumption, free tier for Functions)
resource "azurerm_app_service_plan" "function_plan" {
  name                = "free-tier-func-plan"
  location            = azurerm_resource_group.function_rg.location
  resource_group_name = azurerm_resource_group.function_rg.name
  kind                = "FunctionApp"
  sku {
    tier = "Dynamic" # Consumption plan (free tier)
    size = "Y1"      # Free tier for Azure Functions
  }
}


# Azure Function App (Python, Linux, Consumption plan)
resource "azurerm_function_app" "function_app" {
  name                       = "free-tier-func-app-${random_id.storage.hex}"
  location                   = azurerm_resource_group.function_rg.location
  resource_group_name        = azurerm_resource_group.function_rg.name
  app_service_plan_id        = azurerm_app_service_plan.function_plan.id
  storage_account_name       = azurerm_storage_account.function_sa.name
  storage_account_access_key = azurerm_storage_account.function_sa.primary_access_key
  version                    = "~4"
  os_type                    = "linux"
  site_config {
    linux_fx_version = "Python|3.11"
  }
  app_settings = {
    FUNCTIONS_WORKER_RUNTIME = "python"
    WEBSITE_RUN_FROM_PACKAGE = "1"
  }
  https_only = true
}
