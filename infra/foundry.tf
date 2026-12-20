resource "azapi_resource" "foundry" {
  type      = "Microsoft.CognitiveServices/accounts@2026-11-15-preview"
  name      = local.foundry_name
  parent_id = azurerm_resource_group.main.id
  location  = var.location

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.hosting.id]
  }

  body = {
    kind = "AIServices"
    sku = {
      name = "S0"
    }
    properties = {
      allowProjectManagement = true
      customSubDomainName    = local.foundry_name
      disableLocalAuth       = true
      publicNetworkAccess    = "Enabled"
      agentHostingConfigurations = [
        {
          name                                = "aks"
          hostingType                         = "ManagedCluster"
          clusterResourceId                   = azurerm_kubernetes_cluster.main.id
          hostingManagementIdentityResourceId = azurerm_user_assigned_identity.hosting.id
          storageAccountResourceId            = azurerm_storage_account.snapshots.id
          workloadIdentityResourceId          = azurerm_user_assigned_identity.workload.id
        }
      ]
    }
  }

  depends_on = [
    azurerm_kubernetes_cluster_node_pool.sandbox,
    azurerm_role_assignment.hosting_aks,
    azurerm_role_assignment.hosting_workload_fic,
    azurerm_role_assignment.workload_snapshots,
  ]
}

resource "azapi_resource" "project" {
  type      = "Microsoft.CognitiveServices/accounts/projects@2026-11-15-preview"
  name      = local.project_name
  parent_id = azapi_resource.foundry.id
  location  = var.location

  identity {
    type = "SystemAssigned"
  }

  body = {
    properties = {
      displayName = "FoundryAgentAKS"
    }
  }
}

resource "azapi_resource" "model" {
  type      = "Microsoft.CognitiveServices/accounts/deployments@2026-11-15-preview"
  name      = var.model.name
  parent_id = azapi_resource.foundry.id

  body = {
    sku = {
      name     = var.model.sku
      capacity = var.model.capacity
    }
    properties = {
      model = {
        format  = "OpenAI"
        name    = var.model.name
        version = var.model.version
      }
    }
  }

  depends_on = [azapi_resource.project]
}

resource "azapi_resource" "appinsights_connection" {
  type      = "Microsoft.CognitiveServices/accounts/projects/connections@2026-11-15-preview"
  name      = "appinsights"
  parent_id = azapi_resource.project.id

  body = {
    properties = {
      category = "AppInsights"
      target   = azurerm_application_insights.main.id
      authType = "ApiKey"
      metadata = {
        ApiType    = "Azure"
        ResourceId = azurerm_application_insights.main.id
      }
    }
  }

  sensitive_body = {
    properties = {
      credentials = {
        key = azurerm_application_insights.main.connection_string
      }
    }
  }
}

resource "azurerm_role_assignment" "deployer_project_manager" {
  scope                = azapi_resource.project.id
  role_definition_name = "Foundry Project Manager"
  principal_id         = data.azurerm_client_config.current.object_id
}
