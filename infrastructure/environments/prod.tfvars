###############################################################################
# PRODUCTION environment variable values
#
# Stricter security, geo-redundancy, CMK encryption, and longest retention.
# Requires the GitHub Environment "prod" with required reviewers to be set up
# in repository settings.
###############################################################################

environment               = "prod"
location                  = "australiaeast"
resource_group_name       = "rg-storage-prod-aue"
storage_account_base_name = "myapp"

# --------------------------- Storage Account Settings -------------------------
account_tier             = "Standard"
account_replication_type = "GZRS"            # Highest durability / availability.
account_kind             = "StorageV2"
access_tier              = "Hot"
min_tls_version          = "TLS1_2"

# Production hardening
allow_blob_public_access       = false      # NEVER allow public blob access in prod.
shared_access_key_enabled      = true
default_to_oauth_authentication = false

is_hns_enabled            = false
nfsv3_enabled             = false
large_file_share_enabled  = true
queue_encryption_key_type = "Service"
table_encryption_key_type = "Service"

# ---------------------------------- Network ----------------------------------
network_rules_enabled  = true
network_default_action = "Deny"             # Default deny; explicit allow-list.
network_bypass         = ["AzureServices", "Logging", "Metrics"]
allowed_ip_rules       = []                 # TODO: production jump-box / VPN IPs.
allowed_subnet_ids     = []                 # TODO: production subnet IDs.

# ----------------------- Customer-Managed Keys (CMK) ------------------------
# Production MUST use CMK for regulatory compliance.
identity_type                    = "UserAssigned"
user_assigned_identity_ids       = [
  # TODO: replace with the prod UAMI resource ID.
  # "/subscriptions/<sub-id>/resourceGroups/rg-ids-prod-aue/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-prod-storage-cmk",
]
customer_managed_key_enabled     = true
key_vault_key_id                 = null  # TODO: prod Key Vault key URI.
customer_managed_key_identity_id = null  # TODO: prod UAMI resource ID.

# ------------------------------ Blob Properties -----------------------------
blob_versioning_enabled          = true
blob_change_feed_enabled         = true
blob_last_access_time_enabled    = true
blob_soft_delete_retention_days  = 90
container_soft_delete_retention_days = 90

# ---------------------------- Azure Files Auth ------------------------------
azure_files_authentication_enabled = false

# -------------------------------- Containers --------------------------------
containers = [
  "prod-app-data",
  "prod-config",
  "prod-logs",
  "prod-backups",
  "prod-archives",
]
container_access_type = "private"

# -------------------------------- File Shares -------------------------------
file_shares = {
  appshare = {
    name  = "appshare"
    quota = 500
    acls  = []
  }
}

# --------------------------------- Queues -----------------------------------
queues = [
  "prod-events",
  "prod-notifications",
  "prod-jobs",
  "prod-deadletter",
]

# --------------------------------- Tables -----------------------------------
tables = [
  "prod-state",
  "prod-audit",
  "prod-metrics",
]

# ----------------------------- Diagnostics / Logs ---------------------------
# Production MUST send diagnostics to a centralized Log Analytics workspace.
log_analytics_workspace_id = null  # TODO: /subscriptions/.../workspaces/law-prod-aue

# ---------------------------------- Tags ------------------------------------
tags = {
  Project    = "myapp"
  CostCenter = "engineering"
  Owner      = "platform-team"
  DataClass  = "confidential"
  Compliance = "iso27001,soc2"
  Criticality = "tier-1"
}
