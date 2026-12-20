output "project_endpoint" {
  value = "https://${local.foundry_name}.services.ai.azure.com/api/projects/${local.project_name}"
}

output "acr_name" {
  value = azurerm_container_registry.main.name
}

output "acr_login_server" {
  value = azurerm_container_registry.main.login_server
}

output "model_deployment_name" {
  value = azapi_resource.model.name
}

output "aks_name" {
  value = azurerm_kubernetes_cluster.main.name
}

output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

output "rai_policy_path" {
  value = trimprefix("${azapi_resource.foundry.id}/raiPolicies/Microsoft.DefaultV2", "/subscriptions/${var.subscription_id}")
}
