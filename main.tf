terraform {
  required_version = ">= 1.6"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "tfstatern01"
    container_name       = "tfstate"
    key                  = "prod.tfstate"
    use_azuread_auth     = true # Entra ID auth to the state blob, no storage account keys
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-tapcheck-prod"
  location = var.location
}

resource "azurerm_log_analytics_workspace" "law" {
  name                = "law-tapcheck"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

# Registry for app images. The app repo's pipeline pushes here.
resource "azurerm_container_registry" "acr" {
  name                = var.acr_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "Basic"
  admin_enabled       = false # pulls use a managed identity, pushes use the pipeline's Entra ID identity
}

# Identity the container app uses to pull from ACR - no registry passwords.
resource "azurerm_user_assigned_identity" "apps" {
  name                = "id-tapcheck-apps"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_role_assignment" "apps_acr_pull" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.apps.principal_id
}

# Modules come from the separate modules repo, pinned to a release tag.
# Upgrading a module = a PR here that bumps ?ref=, reviewed with its plan.
module "cae" {
  source                     = "git::https://github.com/ngube-lab/modules.git//container-app-environment?ref=v1.0.0"
  name                       = "cae-tapcheck"
  location                   = azurerm_resource_group.rg.location
  resource_group_name        = azurerm_resource_group.rg.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
}

module "transfer_app" {
  source                       = "git::https://github.com/ngube-lab/modules.git//container-app?ref=v1.0.0"
  name                         = "ca-transfer"
  resource_group_name          = azurerm_resource_group.rg.name
  container_app_environment_id = module.cae.id
  identity_id                  = azurerm_user_assigned_identity.apps.id
  registry_server              = azurerm_container_registry.acr.login_server
  port                         = 8080
  # No image here on purpose: the module starts from a public placeholder
  # and the dotnet-app repo's pipeline deploys the real image.

  depends_on = [azurerm_role_assignment.apps_acr_pull]
}
