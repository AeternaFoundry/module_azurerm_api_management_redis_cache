variable "api_management_redis_caches" {
  description = <<EOT
Map of api_management_redis_caches, attributes below
Required:
    - api_management_id
    - connection_string (or both of the two fields below)
    - connection_string_key_vault_id (with connection_string_key_vault_secret_name, reads connection_string from Key Vault instead)
    - connection_string_key_vault_secret_name (with connection_string_key_vault_id, reads connection_string from Key Vault instead)
    - name
Optional:
    - cache_location
    - description
    - redis_cache_id
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    api_management_id                       = string
    connection_string                       = optional(string)
    connection_string_key_vault_id          = optional(string)
    connection_string_key_vault_secret_name = optional(string)
    name                                    = string
    cache_location                          = optional(string)
    description                             = optional(string)
    redis_cache_id                          = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.api_management_redis_caches : (
        v.connection_string != null || (v.connection_string_key_vault_id != null && v.connection_string_key_vault_secret_name != null)
      )
    ])
    error_message = "must set connection_string, or both connection_string_key_vault_id and connection_string_key_vault_secret_name"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_redis_caches : (
        (v.connection_string_key_vault_id == null) == (v.connection_string_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both connection_string_key_vault_id and connection_string_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_redis_caches : (
        can(regex("^[a-zA-Z0-9]([a-zA-Z0-9-_]{0,78}[a-zA-Z0-9])?$", v.name))
      )
    ])
    error_message = "[from validate.ApiManagementChildName: must match ^[a-zA-Z0-9]([a-zA-Z0-9-_]{0,78}[a-zA-Z0-9])?$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_redis_caches : (
        can(regex("^(/[^/]+/[^/]+)+$", v.api_management_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_redis_caches : (
        v.connection_string == null || (length(v.connection_string) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_redis_caches : (
        v.redis_cache_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.redis_cache_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_redis_caches : (
        v.description == null || (length(v.description) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_redis_caches : (
        v.cache_location == null || ((contains(["default"], v.cache_location)) || (length(trimspace(v.cache_location)) > 0))
      )
    ])
    error_message = "any of: must be one of: \"default\"; must not be empty"
  }
}

