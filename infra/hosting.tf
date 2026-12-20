resource "azurerm_storage_account" "snapshots" {
  name                            = "st${var.name}snap${local.suffix}"
  resource_group_name             = azurerm_resource_group.main.name
  location                        = azurerm_resource_group.main.location
  account_kind                    = "StorageV2"
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  access_tier                     = "Hot"
  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
  is_hns_enabled                  = false
}

resource "azurerm_user_assigned_identity" "hosting" {
  name                = "id-${var.name}-hosting"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
}

resource "azurerm_user_assigned_identity" "workload" {
  name                = "id-${var.name}-workload"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
}

resource "azurerm_role_assignment" "hosting_aks" {
  for_each = toset([
    "Reader",
    "Kubernetes Extension Contributor",
  ])

  scope                = azurerm_kubernetes_cluster.main.id
  role_definition_name = each.value
  principal_id         = azurerm_user_assigned_identity.hosting.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "hosting_workload_fic" {
  scope                = azurerm_user_assigned_identity.workload.id
  role_definition_name = "Managed Identity Federated Identity Credential Contributor"
  principal_id         = azurerm_user_assigned_identity.hosting.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "workload_snapshots" {
  scope                = azurerm_storage_account.snapshots.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.workload.principal_id
  principal_type       = "ServicePrincipal"
}
