###############################################################################
# Azure Storage Account - Input Variables
#
# Every variable is strictly typed and validated. Default values are
# intentionally conservative. Environment-specific values are supplied
# via the corresponding .tfvars file in environments/.
###############################################################################

# ------------------------------ Core / Environment -----------------------------
variable "subscription_id" {
  description = "Azure subscription ID. May also be supplied via ARM_SUBSCRIPTION_ID env var."
  type        = string
  default     = null
  sensitive   = true
}

variable "environment" {
  description = "Deployment environment (dev, test, sit, prod)."
  type        = string

  validation {
    condition     = contains(["dev", "test", "sit", "prod"], var.environment)
    error_message = "environment must be one of: dev, test, sit, prod."
  }
}

variable "location" {
  description = "Azure region in which to deploy the storage account."
  type        = string
  default     = "australiaeast"
}

variable "resource_group_name" {
  description = "Name of the resource group in which to create the storage account. Must already exist."
  type        = string
}

variable "storage_account_base_name" {
  description = "Base name for the storage account (3-11 lowercase alphanumerics). A random suffix and environment prefix will be added."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,11}$", var.storage_account_base_name))
    error_message = "storage_account_base_name must be 3-11 lowercase alphanumeric characters."
  }
}

variable "tags" {
  description = "Common tags to apply to all resources."
  type        = map(string)
  default     = {}
}

# --------------------------- Storage Account Settings -------------------------
variable "account_tier" {
  description = "Performance tier: Standard or Premium."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.account_tier)
    error_message = "account_tier must be Standard or Premium."
  }
}

variable "account_replication_type" {
  description = "Replication strategy. LRS, GRS, RAGRS, ZRS, GZRS, RAGZRS."
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS", "ZRS", "GZRS", "RAGZRS"], var.account_replication_type)
    error_message = "Invalid replication type."
  }
}

variable "account_kind" {
  description = "Storage account kind: StorageV2 (general purpose v2), BlobStorage, FileStorage, BlockBlobStorage."
  type        = string
  default     = "StorageV2"

  validation {
    condition     = contains(["StorageV2", "BlobStorage", "FileStorage", "BlockBlobStorage"], var.account_kind)
    error_message = "Invalid account kind."
  }
}

variable "access_tier" {
  description = "Access tier for blob storage: Hot or Cool."
  type        = string
  default     = "Hot"

  validation {
    condition     = contains(["Hot", "Cool"], var.access_tier)
    error_message = "access_tier must be Hot or Cool."
  }
}

variable "min_tls_version" {
  description = "Minimum TLS version (TLS1_0, TLS1_1, TLS1_2)."
  type        = string
  default     = "TLS1_2"

  validation {
    condition     = contains(["TLS1_0", "TLS1_1", "TLS1_2"], var.min_tls_version)
    error_message = "min_tls_version must be TLS1_0, TLS1_1, or TLS1_2."
  }
}

variable "allow_blob_public_access" {
  description = "Whether anonymous/public access to blobs is allowed. Should be false in production."
  type        = bool
  default     = false
}

variable "shared_access_key_enabled" {
  description = "Allow shared key (account key) authentication. Disable to enforce Azure AD auth."
  type        = bool
  default     = true
}

variable "default_to_oauth_authentication" {
  description = "Default to OAuth (Azure AD) authentication for requests."
  type        = bool
  default     = false
}

variable "is_hns_enabled" {
  description = "Enable hierarchical namespace (Azure Data Lake Gen2)."
  type        = bool
  default     = false
}

variable "nfsv3_enabled" {
  description = "Enable NFSv3 protocol for blobs (requires HNS)."
  type        = bool
  default     = false
}

variable "large_file_share_enabled" {
  description = "Enable large file shares (max 100 TiB). Requires Premium or standard with limited features."
  type        = bool
  default     = false
}

variable "queue_encryption_key_type" {
  description = "Encryption key type for queues: Service or Account."
  type        = string
  default     = "Service"
}

variable "table_encryption_key_type" {
  description = "Encryption key type for tables: Service or Account."
  type        = string
  default     = "Service"
}

# ---------------------------------- Network ----------------------------------
variable "network_rules_enabled" {
  description = "Apply network ACLs (firewall) to the storage account."
  type        = bool
  default     = false
}

variable "network_default_action" {
  description = "Default action when no network rule matches: Allow or Deny."
  type        = string
  default     = "Deny"

  validation {
    condition     = contains(["Allow", "Deny"], var.network_default_action)
    error_message = "network_default_action must be Allow or Deny."
  }
}

variable "network_bypass" {
  description = "Services that bypass network rules. Common: AzureServices, Logging, Metrics."
  type        = set(string)
  default     = ["AzureServices"]
}

variable "allowed_ip_rules" {
  description = "List of public IPv4 addresses/CIDRs allowed to access the storage account."
  type        = list(string)
  default     = []
}

variable "allowed_subnet_ids" {
  description = "List of subnet resource IDs allowed to access the storage account."
  type        = list(string)
  default     = []
}

# ----------------------- Customer-Managed Keys (CMK) ------------------------
variable "identity_type" {
  description = "Type of managed identity for CMK: SystemAssigned, UserAssigned, or null to disable."
  type        = string
  default     = null

  validation {
    condition     = var.identity_type == null || contains(["SystemAssigned", "UserAssigned", "SystemAssigned, UserAssigned"], var.identity_type)
    error_message = "identity_type must be SystemAssigned, UserAssigned, SystemAssigned, UserAssigned, or null."
  }
}

variable "user_assigned_identity_ids" {
  description = "List of user-assigned managed identity resource IDs."
  type        = list(string)
  default     = []
}

variable "customer_managed_key_enabled" {
  description = "Enable customer-managed key (CMK) encryption."
  type        = bool
  default     = false
}

variable "key_vault_key_id" {
  description = "Resource ID of the Key Vault key used for CMK encryption. Required if customer_managed_key_enabled is true."
  type        = string
  default     = null
}

variable "customer_managed_key_identity_id" {
  description = "Resource ID of the user-assigned identity that has access to the Key Vault key."
  type        = string
  default     = null
}

# ------------------------------ Blob Properties -----------------------------
variable "blob_versioning_enabled" {
  description = "Enable blob versioning (keeps prior versions of blobs)."
  type        = bool
  default     = true
}

variable "blob_change_feed_enabled" {
  description = "Enable the blob change feed."
  type        = bool
  default     = true
}

variable "blob_last_access_time_enabled" {
  description = "Track last access time for blobs (used for lifecycle policies)."
  type        = bool
  default     = false
}

variable "blob_soft_delete_retention_days" {
  description = "Days to retain soft-deleted blobs (0 to disable, max 365)."
  type        = number
  default     = 7

  validation {
    condition     = var.blob_soft_delete_retention_days >= 0 && var.blob_soft_delete_retention_days <= 365
    error_message = "Must be 0-365 days."
  }
}

variable "container_soft_delete_retention_days" {
  description = "Days to retain soft-deleted containers (0 to disable, max 365)."
  type        = number
  default     = 7

  validation {
    condition     = var.container_soft_delete_retention_days >= 0 && var.container_soft_delete_retention_days <= 365
    error_message = "Must be 0-365 days."
  }
}

# ---------------------------- Azure Files Auth ------------------------------
variable "azure_files_authentication_enabled" {
  description = "Enable Azure AD / AD DS authentication for Azure Files."
  type        = bool
  default     = false
}

variable "azure_files_authentication" {
  description = "Azure Files authentication configuration object."
  type = object({
    directory_type = string
    domain_name    = string
    domain_guid    = string
    domain_sid     = string
    storage_sid    = string
  })
  default = {
    directory_type = "AD"
    domain_name    = ""
    domain_guid    = ""
    domain_sid     = ""
    storage_sid    = ""
  }
}

# -------------------------------- Containers --------------------------------
variable "containers" {
  description = "List of blob container names to create."
  type        = list(string)
  default     = []
}

variable "container_access_type" {
  description = "Default access level for containers: private, blob, container."
  type        = string
  default     = "private"

  validation {
    condition     = contains(["private", "blob", "container"], var.container_access_type)
    error_message = "container_access_type must be private, blob, or container."
  }
}

# -------------------------------- File Shares -------------------------------
variable "file_shares" {
  description = "Map of file shares to create. Each share has a name and quota in GB."
  type = map(object({
    name  = string
    quota = number
    acls = optional(list(object({
      id          = string
      permissions = string
      start       = optional(string)
      expiry      = optional(string)
    })), [])
  }))
  default = {}
}

# --------------------------------- Queues -----------------------------------
variable "queues" {
  description = "List of storage queue names to create."
  type        = list(string)
  default     = []
}

# --------------------------------- Tables -----------------------------------
variable "tables" {
  description = "List of storage table names to create."
  type        = list(string)
  default     = []
}

# ----------------------------- Diagnostics / Logs ---------------------------
variable "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics Workspace to send diagnostic logs. Set to null to disable."
  type        = string
  default     = null
}

variable "diagnostic_log_categories" {
  description = "List of log categories to enable for diagnostics."
  type        = list(string)
  default = [
    "StorageWrite",
    "StorageRead",
    "StorageDelete",
  ]
}

variable "diagnostic_metric_categories" {
  description = "List of metric categories to enable for diagnostics."
  type        = list(string)
  default = [
    "Capacity",
    "Transaction",
  ]
}
