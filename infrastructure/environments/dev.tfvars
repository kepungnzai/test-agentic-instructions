###############################################################################
# DEV environment variable values
#
# Used by the terraform-plan / terraform-apply workflows when the
# workflow input ENVIRONMENT is "dev".
###############################################################################

environment               = "dev"
location                  = "australiaeast"
resource_group_name       = "rg-storage-dev-aue"
storage_account_base_name = "myapp"           # 3-11 lowercase alphanumerics

# --------------------------- Storage Account Settings -------------------------
account_tier             = "Standard"
account_replication_type = "LRS"             # Cheapest for dev.
account_kind             = "StorageV2"
access_tier              = "Hot"
min_tls_version          = "TLS1_2"

allow_blob_public_access       = false
shared_access_key_enabled      = true
default_to_oauth_authentication = false

is_hns_enabled            = false
nfsv3_enabled             = false
large_file_share_enabled  = false
queue_encryption_key_type = "Service"
table_encryption_key_type = "Service"

# ---------------------------------- Network ----------------------------------
network_rules_enabled  = false             # Open in dev for convenience.
network_default_action = "Allow"
network_bypass         = ["AzureServices"]
allowed_ip_rules       = []
allowed_subnet_ids     = []

# ----------------------- Customer-Managed Keys (CMK) ------------------------
# Disabled in dev. Cost savings; default Microsoft-managed keys are fine.
identity_type                    = null
user_assigned_identity_ids       = []
customer_managed_key_enabled     = false
key_vault_key_id                 = null
customer_managed_key_identity_id = null

# ------------------------------ Blob Properties -----------------------------
blob_versioning_enabled          = true
blob_change_feed_enabled         = true
blob_last_access_time_enabled    = false
blob_soft_delete_retention_days  = 7
container_soft_delete_retention_days = 7

# ---------------------------- Azure Files Auth ------------------------------
azure_files_authentication_enabled = false

# -------------------------------- Containers --------------------------------
containers = [
  "dev-artifacts",
  "dev-logs",
  "dev-tmp",
]
container_access_type = "private"

# -------------------------------- File Shares -------------------------------
file_shares = {
  devshare = {
    name  = "devshare"
    quota = 50             # 50 GB
    acls  = []
  }
}

# --------------------------------- Queues -----------------------------------
queues = [
  "dev-events",
  "dev-notifications",
]

# --------------------------------- Tables -----------------------------------
tables = [
  "dev-state",
]

# ----------------------------- Diagnostics / Logs ---------------------------
# Set to a real workspace ID to enable diagnostics in dev (optional).
log_analytics_workspace_id = null

# ---------------------------------- Tags ------------------------------------
tags = {
  Project     = "myapp"
  CostCenter  = "engineering"
  Owner       = "dev-team"
  DataClass   = "non-sensitive"
}
