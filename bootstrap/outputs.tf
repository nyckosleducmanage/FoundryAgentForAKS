output "github_client_id" {
  value = azurerm_user_assigned_identity.github.client_id
}

output "tenant_id" {
  value = data.azurerm_client_config.current.tenant_id
}

output "tfstate_resource_group" {
  value = azurerm_resource_group.bootstrap.name
}

output "tfstate_storage_account" {
  value = azurerm_storage_account.tfstate.name
}
