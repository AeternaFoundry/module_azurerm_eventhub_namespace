variable "eventhub_namespaces" {
  description = <<EOT
Map of eventhub_namespaces, attributes below
Required:
    - location
    - name
    - resource_group_name
    - sku
Optional:
    - auto_inflate_enabled
    - capacity
    - dedicated_cluster_id
    - local_authentication_enabled
    - maximum_throughput_units
    - minimum_tls_version
    - public_network_access_enabled
    - tags
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - network_rulesets (block):
        - default_action (optional)
        - ip_rule (optional, block):
            - action (optional)
            - ip_mask (optional)
        - public_network_access_enabled (optional)
        - trusted_service_access_enabled (optional)
        - virtual_network_rule (optional, block):
            - ignore_missing_virtual_network_service_endpoint (optional)
            - subnet_id (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                      = string
    name                          = string
    resource_group_name           = string
    sku                           = string
    auto_inflate_enabled          = optional(bool)
    capacity                      = optional(number)
    dedicated_cluster_id          = optional(string)
    local_authentication_enabled  = optional(bool)
    maximum_throughput_units      = optional(number)
    minimum_tls_version           = optional(string)
    public_network_access_enabled = optional(bool)
    tags                          = optional(map(string))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    network_rulesets = optional(list(object({
      default_action = optional(string)
      ip_rule = optional(list(object({
        action  = optional(string)
        ip_mask = optional(string)
      })))
      public_network_access_enabled  = optional(bool)
      trusted_service_access_enabled = optional(bool)
      virtual_network_rule = optional(list(object({
        ignore_missing_virtual_network_service_endpoint = optional(bool)
        subnet_id                                       = optional(string)
      })))
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        can(regex("^[a-zA-Z][-a-zA-Z0-9]{4,48}[a-zA-Z0-9]$", v.name))
      )
    ])
    error_message = "The namespace name can contain only letters, numbers and hyphens. The namespace must start with a letter, and it must end with a letter or number and be between 6 and 50 characters long."
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        contains(["Basic", "Premium", "Standard"], v.sku)
      )
    ])
    error_message = "must be one of: \"Basic\", \"Premium\", \"Standard\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        v.dedicated_cluster_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.dedicated_cluster_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        v.maximum_throughput_units == null || (v.maximum_throughput_units >= 0 && v.maximum_throughput_units <= 40)
      )
    ])
    error_message = "must be between 0 and 40"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        v.network_rulesets == null || alltrue([for item in v.network_rulesets : (item.default_action == null || (contains(["Allow", "Deny"], item.default_action)))])
      )
    ])
    error_message = "must be one of: \"Allow\", \"Deny\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        v.network_rulesets == null || alltrue([for item in v.network_rulesets : (item.virtual_network_rule == null || alltrue([for item in item.virtual_network_rule : (item.subnet_id == null || (can(regex("^(/[^/]+/[^/]+)+$", item.subnet_id))))]))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        v.network_rulesets == null || alltrue([for item in v.network_rulesets : (item.ip_rule == null || alltrue([for item in item.ip_rule : (item.action == null || (contains(["Allow"], item.action)))]))])
      )
    ])
    error_message = "must be one of: \"Allow\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        v.minimum_tls_version == null || (contains(["1.2"], v.minimum_tls_version))
      )
    ])
    error_message = "must be one of: \"1.2\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventhub_namespaces : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

