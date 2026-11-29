terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

# Las credenciales NO van en este archivo: el provider las toma de las variables
# de entorno ARM_SUBSCRIPTION_ID, ARM_CLIENT_ID, ARM_CLIENT_SECRET y ARM_TENANT_ID.
provider "azurerm" {
  features {}
}

# 1. Grupo de recursos
resource "azurerm_resource_group" "rg" {
  name     = "gr-ucb-formula1"
  location = var.location
}

# 2. Cuenta de almacenamiento (capa RAW)
resource "azurerm_storage_account" "storage" {
  name                     = "stucbformula1${var.sufijo}"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"
  min_tls_version          = "TLS1_2"
}

# Contenedor RAW donde viven los CSV originales
resource "azurerm_storage_container" "raw" {
  name                  = "raw"
  storage_account_name  = azurerm_storage_account.storage.name
  container_access_type = "private"
}

# Archivos CSV de origen (solo los necesarios para el modelo)
locals {
  archivos_raw = fileset(path.module, "data/*.csv")
}

resource "azurerm_storage_blob" "raw_files" {
  for_each = local.archivos_raw

  name                   = each.value
  storage_account_name   = azurerm_storage_account.storage.name
  storage_container_name = azurerm_storage_container.raw.name
  type                   = "Block"
  source                 = "${path.module}/${each.value}"
  content_type           = "text/csv"
}

# 3. Servidor SQL en la misma region
resource "azurerm_mssql_server" "sql_server" {
  name                         = "sql-ucb-server-formula1-${var.sufijo}"
  resource_group_name          = azurerm_resource_group.rg.name
  location                     = azurerm_resource_group.rg.location
  version                      = "12.0"
  administrator_login          = "franklin"
  administrator_login_password = var.sql_admin_password
  minimum_tls_version          = "1.2"
}

# Permitir servicios de Azure (Data Factory) y acceso desde cualquier IP para el editor de consultas
resource "azurerm_mssql_firewall_rule" "allow_azure_services" {
  name             = "AllowAzureServices"
  server_id        = azurerm_mssql_server.sql_server.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

# Base de datos del data warehouse (bronze, silver y gold en la misma base)
resource "azurerm_mssql_database" "dw" {
  name                        = "dw_formula_1"
  server_id                   = azurerm_mssql_server.sql_server.id
  collation                   = "SQL_Latin1_General_CP1_CI_AS"
  sku_name                    = "GP_S_Gen5_1"
  max_size_gb                 = 32
  min_capacity                = 0.5
  auto_pause_delay_in_minutes = 60
}

# 4. Azure Data Factory (orquestacion de bronze, silver y gold)
resource "azurerm_data_factory" "adf" {
  name                = "adf-ucb-formula1-us-${var.sufijo}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location

  identity {
    type = "SystemAssigned"
  }
}

# Regla para poder entrar al servidor desde mi PC (editor de consultas del portal y SSMS)
resource "azurerm_mssql_firewall_rule" "mi_ip" {
  name             = "mi-ip-casa"
  server_id        = azurerm_mssql_server.sql_server.id
  start_ip_address = "177.222.101.151"
  end_ip_address   = "177.222.101.151"
}
