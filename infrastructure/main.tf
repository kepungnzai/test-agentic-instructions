###############################################################################
# Azure Storage Account - Main Configuration
#
# This file defines the Azure Storage Account resource along with
# supporting resources (blob containers, file shares, queues, tables).
#
# All values are driven by variables defined in variables.tf, with
# environment-specific values supplied via .tfvars files.
###############################################################################

# Generate a random suffix to ensure globally unique storage account names
# Storage account names must be 3-24 chars, lowercase letters and numbers only.
resource "random_string" "storage_suffix" {
  length  = 4
  upper   = false
  numeric = true
  lower   = true
  special = false
}

locals {
  # Construct a sanitized, unique storage account name
  # Format: st<env><basename><random> (e.g., stdevmystoragea1b2)
  storage_account_name = substr(
    lower(replace(
      "st${var.environment}${var.storage_account_base_name}${random_string.storage_suffix.result}",
      "/[^a-z0-9]/",
      ""
    )),
    0,
    24
  )

  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      ManagedBy   = "Terraform"
      Module      = "azure-storage-account"
    }
  )
}

# Primary Azure Storage Account
resource "azurerm_storage_account" "this" {
  name                     = local.storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type
  account_kind             = var.account_kind
  access_tier              = var.access_tier
  min_tls_version          = var.min_tls_version
  https_traffic_only_enabled = true
  allow_blob_public_access = var.allow_blob_public_access
  shared_access_key_enabled = var.shared_access_key_enabled
  default_to_oauth_authentication = var.default_to_oauth_authentication
  is_hns_enabled           = var.is_hns_enabled
  nfsv3_enabled            = var.nfsv3_enabled
  large_file_share_enabled = var.large_file_share_enabled
  queue_encryption_key_type = var.queue_encryption_key_type
  table_encryption_key_type = var.table_encryption_key_type

  # Network rules - applied only if network_rules block is defined
  dynamic "network_rules" {
    for_each = var.network_rules_enabled ? [1] : []
    content {
      default_action             = var.network_default_action
      bypass                     = var.network_bypass
      ip_rules                   = var.allowed_ip_rules
      virtual_network_subnet_ids = var.allowed_subnet_ids
    }
  }

  # Identity block for Customer-Managed Keys (CMK) encryption
  dynamic "identity" {
    for_each = var.identity_type != null ? [1] : []
    content {
      type         = var.identity_type
      identity_ids = var.identity_type == "UserAssigned" ? var.user_assigned_identity_ids : null
    }
  }

  # Customer-managed key configuration
  dynamic "customer_managed_key" {
    for_each = var.customer_managed_key_enabled ? [1] : []
    content {
      key_vault_key_id          = var.key_vault_key_id
      user_assigned_identity_id = var.customer_managed_key_identity_id
    }
  }

  # Blob properties (lifecycle management, versioning, soft delete)
  blob_properties {
    versioning_enabled            = var.blob_versioning_enabled
    change_feed_enabled           = var.blob_change_feed_enabled
    last_access_time_enabled     = var.blob_last_access_time_enabled

    dynamic "container_delete_retention_policy" {
      for_each = var.container_soft_delete_retention_days > 0 ? [1] : []
      content {
        days = var.container_soft_delete_retention_days
      }
    }

    dynamic "delete_retention_policy" {
      for_each = var.blob_soft_delete_retention_days > 0 ? [1] : []
      content {
        days = var.blob_soft_delete_retention_days
      }
    }
  }

  # Azure Files authentication (AD DS / AAD-Kerberos)
  dynamic "azure_files_authentication" {
    for_each = var.azure_files_authentication_enabled ? [var.azure_files_authentication] : []
    content {
      directory_type = azure_files_authentication.value.directory_type
      active_directory {
        domain_name         = azure_files_authentication.value.domain_name
        domain_guid         = azure_files_authentication.value.domain_guid
        domain_sid          = azure_files_authentication.value.domain_sid
        storage_sid         = azure_files_authentication.value.storage_sid
      }
    }
  }

  tags = local.common_tags
}

###############################################################################
# Blob Containers
###############################################################################
resource "azurerm_storage_container" "this" {
  for_each              = toset(var.containers)
  name                  = each.value
  storage_account_name  = azurerm_storage_account.this.name
  container_access_type = var.container_access_type
}

###############################################################################
# File Shares
###############################################################################
resource "azurerm_storage_share" "this" {
  for_each            = { for idx, share in var.file_shares : share.name => share }
  name                = each.value.name
  storage_account_name = azurerm_storage_account.this.name
  quota               = each.value.quota

  dynamic "acl" {
    for_each = each.value.acls
    content {
      id = acl.value.id
      access_policy {
        permissions = acl.value.permissions
        start       = acl.value.start
        expiry      = acl.value.expiry
      }
    }
  }
}

###############################################################################
# Storage Queues
###############################################################################
resource "azurerm_storage_queue" "this" {
  for_each             = toset(var.queues)
  name                 = each.value
  storage_account_name = azurerm_storage_account.this.name
}

###############################################################################
# Storage Tables
###############################################################################
resource "azurerm_storage_table" "this" {
  for_each             = toset(var.tables)
  name                 = each.value
  storage_account_name = azurerm_storage_account.this.name
}

###############################################################################
# Diagnostic Settings - Send logs to Log Analytics Workspace (optional)
###############################################################################
resource "azurerm_monitor_diagnostic_setting" "this" {
  for_each                   = var.log_analytics_workspace_id != null ? toset(["storage"]) : []
  name                       = "${local.storage_account_name}-diagnostics"
  target_resource_id         = azurerm_storage_account.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  dynamic "enabled_log" {
    for_each = var.diagnostic_log_categories
    content {
      category = enabled_log.value
    }
  }

  dynamic "metric" {
    for_each = var.diagnostic_metric_categories
    content {
      category = metric.value
      enabled  = true
    }
  }
}
