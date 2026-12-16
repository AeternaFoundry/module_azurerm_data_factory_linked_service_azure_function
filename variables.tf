variable "data_factory_linked_service_azure_functions" {
  description = <<EOT
Map of data_factory_linked_service_azure_functions, attributes below
Required:
    - data_factory_id
    - name
    - url
Optional:
    - additional_properties
    - annotations
    - description
    - integration_runtime_name
    - key
    - key_key_vault_id (with key_key_vault_secret_name, reads key from Key Vault instead)
    - key_key_vault_secret_name (with key_key_vault_id, reads key from Key Vault instead)
    - parameters
    - key_vault_key (block):
        - linked_service_name (required)
        - secret_name (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    data_factory_id           = string
    name                      = string
    url                       = string
    additional_properties     = optional(map(string))
    annotations               = optional(list(string))
    description               = optional(string)
    integration_runtime_name  = optional(string)
    key                       = optional(string)
    key_key_vault_id          = optional(string)
    key_key_vault_secret_name = optional(string)
    parameters                = optional(map(string))
    key_vault_key = optional(object({
      linked_service_name = string
      secret_name         = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.data_factory_linked_service_azure_functions : (
        (v.key_key_vault_id == null) == (v.key_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both key_key_vault_id and key_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_factory_linked_service_azure_functions : (
        !can(regex("^[-.+?/<>*%&:\\\\]+$", v.name))
      )
    ])
    error_message = "any of '-' '.', '+', '?', '/', '<', '>', '*', '%', '&', ':', '\\', are not allowed"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_factory_linked_service_azure_functions : (
        can(regex("^(/[^/]+/[^/]+)+$", v.data_factory_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_factory_linked_service_azure_functions : (
        length(v.url) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_factory_linked_service_azure_functions : (
        v.key == null || (length(v.key) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_factory_linked_service_azure_functions : (
        v.description == null || (length(v.description) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_factory_linked_service_azure_functions : (
        v.key_vault_key == null || (!can(regex("^[-.+?/<>*%&:\\\\]+$", v.key_vault_key.linked_service_name)))
      )
    ])
    error_message = "any of '-' '.', '+', '?', '/', '<', '>', '*', '%', '&', ':', '\\', are not allowed"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_factory_linked_service_azure_functions : (
        v.key_vault_key == null || (length(v.key_vault_key.secret_name) <= 127)
      )
    ])
    error_message = "[from keyvault.ValidateNestedItemName: invalid when len(value) > 127]"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_factory_linked_service_azure_functions : (
        v.integration_runtime_name == null || (length(v.integration_runtime_name) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

