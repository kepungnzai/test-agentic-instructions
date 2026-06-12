###############################################################################
# TEST environment variable values
#
# Mirrors dev but with slightly more durability (ZRS) for integration testing.
###############################################################################

environment               = "test"
location                  = "australiaeast"
resource_group_name       = "rg-storage-test-aue"
storage_account_base_name = "myapp"

# --------------------------- Storage Account Settings -------------------------
account_tier             = "Standard"
account_replication_type = "ZRS"             # Zone-redundant for HA testing.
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
network_rules_enabled  = false
network_default_action = "Allow"
network_bypass         = ["AzureServices"]
allowed_ip_rules       = []
allowed_subnet_ids     = []

# ----------------------- Customer-Managed Keys (CMK) ------------------------
identity_type                    = null
user_assigned_identity_ids       = []
customer_managed_key_enabled     = false
key_vault_key_id                 = null
customer_managed_key_identity_id = null

# ------------------------------ Blob Properties -----------------------------
blob_versioning_enabled          = true
blob_change_feed_enabled         = true
blob_last_access_time_enabled    = false
blob_soft_delete_retention_days  = 14
container_soft_delete_retention_days = 14

# ---------------------------- Azure Files Auth ------------------------------
azure_files_authentication_enabled = false

# -------------------------------- Containers --------------------------------
containers = [
  "test-artifacts",
  "test-logs",
  "test-data",
]
container_access_type = "private"

# -------------------------------- File Shares -------------------------------
file_shares = {
  testshare = {
    name  = "testshare"
    quota = 100
    acls  = []
  }
}

# --------------------------------- Queues -----------------------------------
queues = [
  "test-events",
  "test-notifications",
  "test-jobs",
]

# --------------------------------- Tables -----------------------------------
tables = [
  "test-state",
  "test-results",
]

# ----------------------------- Diagnostics / Logs ---------------------------
log_analytics_workspace_id = null

# ---------------------------------- Tags ------------------------------------
tags = {
  Project    = "myapp"
  CostCenter = "engineering"
  Owner      = "test-team"
  DataClass  = "non-sensitive"
}
