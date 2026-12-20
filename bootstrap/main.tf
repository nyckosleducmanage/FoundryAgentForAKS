data "azurerm_client_config" "current" {}

data "azurerm_subscription" "current" {}

locals {
  suffix = substr(replace(var.subscription_id, "-", ""), 0, 8)
}

resource "azurerm_resource_provider_registration" "kubernetes_configuration" {
  name = "Microsoft.KubernetesConfiguration"
}

resource "azurerm_resource_group" "bootstrap" {
  name     = "rg-faaks-bootstrap"
  location = var.location
}

resource "azurerm_storage_account" "tfstate" {
  name                            = "stfaakstf${local.suffix}"
  resource_group_name             = azurerm_resource_group.bootstrap.name
  location                        = azurerm_resource_group.bootstrap.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
  default_to_oauth_authentication = true

  blob_properties {
    versioning_enabled = true
  }
}

resource "azurerm_storage_container" "tfstate" {
  name               = "tfstate"
  storage_account_id = azurerm_storage_account.tfstate.id
}

resource "azurerm_user_assigned_identity" "github" {
  name                = "id-faaks-github"
  resource_group_name = azurerm_resource_group.bootstrap.name
  location            = azurerm_resource_group.bootstrap.location
}

resource "azurerm_federated_identity_credential" "github" {
  for_each = {
    main         = "ref:refs/heads/main"
    pull-request = "pull_request"
  }

  name                      = "github-${each.key}"
  user_assigned_identity_id = azurerm_user_assigned_identity.github.id
  issuer                    = "https://token.actions.githubusercontent.com"
  audience                  = ["api://AzureADTokenExchange"]
  subject                   = "${var.github_oidc_subject_prefix}:${each.value}"
}

resource "azurerm_role_assignment" "github" {
  for_each = toset([
    "Contributor",
    "Role Based Access Control Administrator",
  ])

  scope                = data.azurerm_subscription.current.id
  role_definition_name = each.value
  principal_id         = azurerm_user_assigned_identity.github.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "tfstate" {
  for_each = {
    github   = azurerm_user_assigned_identity.github.principal_id
    operator = data.azurerm_client_config.current.object_id
  }

  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = each.value
}
