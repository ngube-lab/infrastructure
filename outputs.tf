# Copy these into the dotnet-app repo's GitHub variables.
output "transfer_url" {
  value = "https://${module.transfer_app.fqdn}"
}
output "RESOURCE_GROUP" {
  value = azurerm_resource_group.rg.name
}
output "ACR_NAME" {
  value = azurerm_container_registry.acr.name
}
output "CONTAINER_APP" {
  value = module.transfer_app.name
}
