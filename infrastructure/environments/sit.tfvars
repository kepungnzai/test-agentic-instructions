###############################################################################
# SIT (System Integration Test) environment variable values
#
# Production-like settings with tighter security controls.
###############################################################################

environment               = "sit"
location                  = "australiaeast"
resource_group_name       = "rg-storage-sit-aue"
storage_account_base_name = "myapp"

# --------------------------- Storage Account Settings -------------------------
account_tier             = "Standard"
account_replication_type = "GZRS"            # Geo-zone-redundant.
account_kind             = "StorageV2"
access_tier              = "Hot"
min_tls_version          = "TLS1_2"

allow_blob_public_access       = false
shared_access_key_enabled      = true
default_to_oauth_authentication = false

is_hns_enabled            = false
nfsv3_enabled             = false
large_file_share_enabled  = true
queue_encryption_key_type = "Service"
table_encryption_key_type = "Service"

# ---------------------------------- Network ----------------------------------
network_rules_enabled  = true
network_default_action = "Deny"
network_bypass         = ["AzureServices", "Logging", "Metrics"]
allowed_ip_rules       = []                 # Populate with SIT runner CIDR.
allowed_subnet_ids     = []                 # Populate with SIT subnet IDs.

# ----------------------- Customer-Managed Keys (CMK) ------------------------
# SIT uses CMK to validate the encryption path used in production.
identity_type                    = "UserAssigned"
user_assigned_identity_ids       = [
  # "/subscriptions/<sub-id>/resourceGroups/rg-ids-sit-aue/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-sit-storage-cmk",
]
customer_managed_key_enabled     = true
key_vault_key_id                 = null  # e.g. https://<vault>.vault.azure.net/keys/storage-key/<ver>
customer_managed_key_identity_id = null  # Resource ID of the UAMI above.

# ------------------------------ Blob Properties -----------------------------
blob_versioning_enabled          = true
blob_change_feed_enabled         = true
blob_last_access_time_enabled    = true
blob_soft_delete_retention_days  = 30
container_soft_delete_retention_days = 30

# ---------------------------- Azure Files Auth ------------------------------
azure_files_authentication_enabled = false

# -------------------------------- Containers --------------------------------
containers = [
  "sit-app-data",
  "sit-config",
  "sit-logs",
  "sit-backups",
]
container_access_type = "private"

# -------------------------------- File Shares -------------------------------
file_shares = {
  appshare = {
    name  = "appshare"
    quota = 200
    acls  = []
  }
}

# --------------------------------- Queues -----------------------------------
queues = [
  "sit-events",
  "sit-notifications",
  "sit-jobs",
  "sit-deadletter",
]

# --------------------------------- Tables -----------------------------------
tables = [
  "sit-state",
  "sit-audit",
]

# ----------------------------- Diagnostics / Logs ---------------------------
# Wire to the SIT Log Analytics workspace.
log_analytics_workspace_id = null  # e.g. /subscriptions/<sub>/resourceGroups/rg-log-sit-aue/providers/Microsoft.OperationalInsights/workspaces/law-sit-aue

# ---------------------------------- Tags ------------------------------------
tags = {
  Project    = "myapp"
  CostCenter = "engineering"
  Owner      = "platform-team"
  DataClass  = "internal"
  Compliance = "iso27001"
}
