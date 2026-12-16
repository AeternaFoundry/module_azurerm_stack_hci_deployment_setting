variable "stack_hci_deployment_settings" {
  description = <<EOT
Map of stack_hci_deployment_settings, attributes below
Required:
    - arc_resource_ids
    - stack_hci_cluster_id
    - version
    - scale_unit (block):
        - active_directory_organizational_unit_path (required)
        - bitlocker_boot_volume_enabled (optional)
        - bitlocker_data_volume_enabled (optional)
        - cluster (required, block):
            - azure_service_endpoint (required)
            - cloud_account_name (required)
            - name (required)
            - witness_path (required)
            - witness_type (required)
        - credential_guard_enabled (optional)
        - domain_fqdn (required)
        - drift_control_enabled (optional)
        - drtm_protection_enabled (optional)
        - episodic_data_upload_enabled (optional)
        - eu_location_enabled (optional)
        - host_network (required, block):
            - intent (required, block):
                - adapter (required)
                - adapter_property_override (optional, block):
                    - jumbo_packet (optional)
                    - network_direct (optional)
                    - network_direct_technology (optional)
                - adapter_property_override_enabled (optional)
                - name (required)
                - qos_policy_override (optional, block):
                    - bandwidth_percentage_smb (optional)
                    - priority_value8021_action_cluster (optional)
                    - priority_value8021_action_smb (optional)
                - qos_policy_override_enabled (optional)
                - traffic_type (required)
                - virtual_switch_configuration_override (optional, block):
                    - enable_iov (optional)
                    - load_balancing_algorithm (optional)
                - virtual_switch_configuration_override_enabled (optional)
            - storage_auto_ip_enabled (optional)
            - storage_connectivity_switchless_enabled (optional)
            - storage_network (required, block):
                - name (required)
                - network_adapter_name (required)
                - vlan_id (required)
        - hvci_protection_enabled (optional)
        - infrastructure_network (required, block):
            - dhcp_enabled (optional)
            - dns_server (required)
            - gateway (required)
            - ip_pool (required, block):
                - ending_address (required)
                - starting_address (required)
            - subnet_mask (required)
        - name_prefix (required)
        - optional_service (required, block):
            - custom_location (required)
        - physical_node (required, block):
            - ipv4_address (required)
            - name (required)
        - secrets_location (required)
        - side_channel_mitigation_enabled (optional)
        - smb_cluster_encryption_enabled (optional)
        - smb_signing_enabled (optional)
        - storage (required, block):
            - configuration_mode (required)
        - streaming_data_client_enabled (optional)
        - wdac_enabled (optional)
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
EOT

  type = map(object({
    arc_resource_ids     = list(string)
    stack_hci_cluster_id = string
    version              = string
    scale_unit = list(object({
      active_directory_organizational_unit_path = string
      bitlocker_boot_volume_enabled             = optional(bool)
      bitlocker_data_volume_enabled             = optional(bool)
      cluster = object({
        azure_service_endpoint = string
        cloud_account_name     = string
        name                   = string
        witness_path           = string
        witness_type           = string
      })
      credential_guard_enabled     = optional(bool)
      domain_fqdn                  = string
      drift_control_enabled        = optional(bool)
      drtm_protection_enabled      = optional(bool)
      episodic_data_upload_enabled = optional(bool)
      eu_location_enabled          = optional(bool)
      host_network = object({
        intent = list(object({
          adapter = list(string)
          adapter_property_override = optional(object({
            jumbo_packet              = optional(string)
            network_direct            = optional(string)
            network_direct_technology = optional(string)
          }))
          adapter_property_override_enabled = optional(bool)
          name                              = string
          qos_policy_override = optional(object({
            bandwidth_percentage_smb          = optional(string)
            priority_value8021_action_cluster = optional(string)
            priority_value8021_action_smb     = optional(string)
          }))
          qos_policy_override_enabled = optional(bool)
          traffic_type                = list(string)
          virtual_switch_configuration_override = optional(object({
            enable_iov               = optional(string)
            load_balancing_algorithm = optional(string)
          }))
          virtual_switch_configuration_override_enabled = optional(bool)
        }))
        storage_auto_ip_enabled                 = optional(bool)
        storage_connectivity_switchless_enabled = optional(bool)
        storage_network = list(object({
          name                 = string
          network_adapter_name = string
          vlan_id              = string
        }))
      })
      hvci_protection_enabled = optional(bool)
      infrastructure_network = list(object({
        dhcp_enabled = optional(bool)
        dns_server   = list(string)
        gateway      = string
        ip_pool = list(object({
          ending_address   = string
          starting_address = string
        }))
        subnet_mask = string
      }))
      name_prefix = string
      optional_service = object({
        custom_location = string
      })
      physical_node = list(object({
        ipv4_address = string
        name         = string
      }))
      secrets_location                = string
      side_channel_mitigation_enabled = optional(bool)
      smb_cluster_encryption_enabled  = optional(bool)
      smb_signing_enabled             = optional(bool)
      storage = object({
        configuration_mode = string
      })
      streaming_data_client_enabled = optional(bool)
      wdac_enabled                  = optional(bool)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        length(v.scale_unit) >= 1
      )
    ])
    error_message = "Each scale_unit list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (length(item.host_network.intent) >= 1)])
      )
    ])
    error_message = "Each intent list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (length(item.host_network.storage_network) >= 1)])
      )
    ])
    error_message = "Each storage_network list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (length(item.infrastructure_network) >= 1)])
      )
    ])
    error_message = "Each infrastructure_network list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.infrastructure_network : (length(item.ip_pool) >= 1)]))])
      )
    ])
    error_message = "Each ip_pool list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (length(item.physical_node) >= 1)])
      )
    ])
    error_message = "Each physical_node list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for x in v.arc_resource_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+$", v.version))
      )
    ])
    error_message = "the version must be a set of numbers separated by dots: `10.0.0.1`"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (length(item.active_directory_organizational_unit_path) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (can(regex("^[a-zA-Z0-9-]{3,15}$", item.cluster.name)))])
      )
    ])
    error_message = "the cluster name must be 3-15 characters long and contain only letters, numbers and hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (can(regex("^(?:[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\\.)+[a-zA-Z]{2,}$", item.cluster.azure_service_endpoint)))])
      )
    ])
    error_message = "`azure_service_endpoint` must be a valid domain name, for example, \"core.windows.net\""
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (can(regex("\\A([a-z0-9]{3,24})\\z", item.cluster.cloud_account_name)))])
      )
    ])
    error_message = "can only consist of lowercase letters and numbers, and must be between 3 and 24 characters long"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (contains(["Cloud", "FileShare"], item.cluster.witness_type))])
      )
    ])
    error_message = "must be one of: \"Cloud\", \"FileShare\""
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (length(item.cluster.witness_path) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (can(regex("^(?:[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\\.)+[a-zA-Z]{2,}$", item.domain_fqdn)))])
      )
    ])
    error_message = "`domain_fqdn` must be a valid domain name, for example, \"jumpstart.local\""
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.intent : (length(item.name) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.intent : (alltrue([for x in item.adapter : length(x) > 0]))]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.intent : (alltrue([for x in item.traffic_type : contains(["Compute", "Storage", "Management"], x)]))]))])
      )
    ])
    error_message = "must be one of: \"Compute\", \"Storage\", \"Management\""
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.intent : (item.adapter_property_override == null || (item.adapter_property_override.jumbo_packet == null || (length(item.adapter_property_override.jumbo_packet) > 0)))]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.intent : (item.adapter_property_override == null || (item.adapter_property_override.network_direct == null || (length(item.adapter_property_override.network_direct) > 0)))]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.intent : (item.adapter_property_override == null || (item.adapter_property_override.network_direct_technology == null || (length(item.adapter_property_override.network_direct_technology) > 0)))]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.intent : (item.qos_policy_override == null || (item.qos_policy_override.bandwidth_percentage_smb == null || (length(item.qos_policy_override.bandwidth_percentage_smb) > 0)))]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.intent : (item.qos_policy_override == null || (item.qos_policy_override.priority_value8021_action_cluster == null || (length(item.qos_policy_override.priority_value8021_action_cluster) > 0)))]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.intent : (item.qos_policy_override == null || (item.qos_policy_override.priority_value8021_action_smb == null || (length(item.qos_policy_override.priority_value8021_action_smb) > 0)))]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.intent : (item.virtual_switch_configuration_override == null || (item.virtual_switch_configuration_override.enable_iov == null || (length(item.virtual_switch_configuration_override.enable_iov) > 0)))]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.intent : (item.virtual_switch_configuration_override == null || (item.virtual_switch_configuration_override.load_balancing_algorithm == null || (length(item.virtual_switch_configuration_override.load_balancing_algorithm) > 0)))]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.storage_network : (length(item.name) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.storage_network : (length(item.network_adapter_name) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.host_network.storage_network : (length(item.vlan_id) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (can(regex("^[a-zA-Z0-9-]{1,8}$", item.name_prefix)))])
      )
    ])
    error_message = "the naming prefix must be 1-8 characters long and contain only letters, numbers and hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (length(item.optional_service.custom_location) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (alltrue([for item in item.physical_node : (length(item.name) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stack_hci_deployment_settings : (
        alltrue([for item in v.scale_unit : (contains(["Express", "InfraOnly", "KeepStorage"], item.storage.configuration_mode))])
      )
    ])
    error_message = "must be one of: \"Express\", \"InfraOnly\", \"KeepStorage\""
  }
  # Note: 9 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

