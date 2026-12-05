terraform {
  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

data "azuread_client_config" "current" {}

resource "azuread_application" "github" {
  display_name = var.app_name
  owners       = [data.azuread_client_config.current.object_id]
}

resource "azuread_service_principal" "github" {
  client_id = azuread_application.github.client_id
  owners    = [data.azuread_client_config.current.object_id]
}

resource "azuread_application_federated_identity_credential" "branch" {
  application_id = azuread_application.github.id
  display_name   = "github-${var.branch}"
  description    = "GitHub Actions on ${var.github_owner}/${var.github_repo}, branch ${var.branch}"
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_owner}@${var.github_owner_id}/${var.github_repo}@${var.github_repo_id}:ref:refs/heads/${var.branch}"
  audiences      = ["api://AzureADTokenExchange"]
}

resource "azurerm_role_assignment" "github" {
  scope                = var.resource_group_id
  role_definition_name = var.role_name
  principal_id         = azuread_service_principal.github.object_id
}
