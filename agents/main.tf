resource "azapi_data_plane_resource" "agent" {
  for_each = var.agents

  type      = "Microsoft.Foundry/agents@v1"
  name      = each.key
  parent_id = trimprefix(trimsuffix(var.project_endpoint, "/"), "https://")

  body = {
    name = each.key
    definition = {
      kind = "hosted"
      container_configuration = {
        image = var.image
      }
      cpu    = "0.25"
      memory = "0.5Gi"
      protocol_versions = [
        {
          protocol = "responses"
          version  = "2.0.0"
        }
      ]
      environment_variables = {
        AZURE_AI_MODEL_DEPLOYMENT_NAME = var.model_deployment_name
        INSTRUCTIONS                   = each.value
      }
      rai_config = {
        rai_policy_name = var.rai_policy_id
      }
      session_configuration = {
        idle_timeout_seconds = 120
      }
    }
  }

  response_export_values = ["versions.latest.version"]
}
