###############################################################################
# Azure Storage Account - Outputs
###############################################################################

output "storage_account_id" {
  description = "Resource ID of the storage account."
  value       = azurerm_storage_account.this.id
}

output "storage_account_name" {
  description = "Name of the storage account."
  value       = azurerm_storage_account.this.name
}

output "storage_account_primary_blob_endpoint" {
  description = "Primary blob endpoint URL."
  value       = azurerm_storage_account.this.primary_blob_endpoint
}

output "storage_account_primary_file_endpoint" {
  description = "Primary file (Azure Files) endpoint URL."
  value       = azurerm_storage_account.this.primary_file_endpoint
}

output "storage_account_primary_queue_endpoint" {
  description = "Primary queue endpoint URL."
  value       = azurerm_storage_account.this.primary_queue_endpoint
}

output "storage_account_primary_table_endpoint" {
  description = "Primary table endpoint URL."
  value       = azurerm_storage_account.this.primary_table_endpoint
}

output "storage_account_primary_connection_string" {
  description = "Primary connection string (uses shared key - sensitive)."
  value       = azurerm_storage_account.this.primary_connection_string
  sensitive   = true
}

output "storage_account_primary_access_key" {
  description = "Primary shared access key (sensitive)."
  value       = azurerm_storage_account.this.primary_access_key
  sensitive   = true
}

output "storage_account_secondary_access_key" {
  description = "Secondary shared access key (sensitive)."
  value       = azurerm_storage_account.this.secondary_access_key
  sensitive   = true
}

output "storage_account_primary_blob_host" {
  description = "Primary blob host."
  value       = azurerm_storage_account.this.primary_blob_host
}

output "storage_account_location" {
  description = "Azure region the storage account is deployed in."
  value       = azurerm_storage_account.this.location
}

output "containers" {
  description = "Map of blob container names -> resource IDs."
  value = {
    for k, v in azurerm_storage_container.this : k => v.id
  }
}

output "file_shares" {
  description = "Map of file share names -> resource IDs."
  value = {
    for k, v in azurerm_storage_share.this : k => v.id
  }
}

output "queues" {
  description = "Map of queue names -> resource IDs."
  value = {
    for k, v in azurerm_storage_queue.this : k => v.id
  }
}

output "tables" {
  description = "Map of table names -> resource IDs."
  value = {
    for k, v in azurerm_storage_table.this : k => v.id
  }
}

output "resource_group_name" {
  description = "Resource group containing the storage account."
  value       = var.resource_group_name
}
