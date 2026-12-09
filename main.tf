data "azurerm_key_vault_secret" "key" {
  for_each     = { for k, v in var.data_factory_linked_service_azure_functions : k => v if v.key_key_vault_id != null && v.key_key_vault_secret_name != null }
  name         = each.value.key_key_vault_secret_name
  key_vault_id = each.value.key_key_vault_id
}
resource "azurerm_data_factory_linked_service_azure_function" "data_factory_linked_service_azure_functions" {
  for_each = var.data_factory_linked_service_azure_functions

  data_factory_id          = each.value.data_factory_id
  name                     = each.value.name
  url                      = each.value.url
  additional_properties    = each.value.additional_properties
  annotations              = each.value.annotations
  description              = each.value.description
  integration_runtime_name = each.value.integration_runtime_name
  key                      = each.value.key != null ? each.value.key : try(data.azurerm_key_vault_secret.key[each.key].value, null)
  parameters               = each.value.parameters

  dynamic "key_vault_key" {
    for_each = each.value.key_vault_key != null ? [each.value.key_vault_key] : []
    content {
      linked_service_name = key_vault_key.value.linked_service_name
      secret_name         = key_vault_key.value.secret_name
    }
  }

  dynamic "timeouts" {
    for_each = each.value.timeouts != null ? [each.value.timeouts] : []
    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}

