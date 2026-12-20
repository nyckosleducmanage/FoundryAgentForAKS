output "agent_versions" {
  value = { for name, agent in azapi_data_plane_resource.agent : name => agent.output.versions.latest.version }
}
