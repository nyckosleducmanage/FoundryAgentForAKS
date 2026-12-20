resource "azurerm_role_assignment" "readers_foundry_user" {
  for_each = toset(var.readers)

  scope                = azapi_resource.project.id
  role_definition_name = "Foundry User"
  principal_id         = each.value
}

resource "azurerm_role_assignment" "readers_aks" {
  for_each = toset(var.readers)

  scope                = azurerm_kubernetes_cluster.main.id
  role_definition_name = "Azure Kubernetes Service RBAC Reader"
  principal_id         = each.value
}
