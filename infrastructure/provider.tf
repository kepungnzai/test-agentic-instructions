###############################################################################
# Terraform & Provider Configuration
#
# Pinning the azurerm provider version ensures reproducible builds.
###############################################################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }

  # -------------------------------------------------------------------
  # Backend configuration.
  #
  # For production, configure a remote backend (Azure Storage, Terraform
  # Cloud, etc.) so state is shared and locked. The example below shows
  # how to wire Azure Storage as the backend. Replace the placeholders
  # via -backend-config arguments or a backend.hcl file (DO NOT hardcode
  # credentials here).
  #
  # backend "azurerm" {
  #   resource_group_name  = "rg-tfstate"
  #   storage_account_name = "sttfstateexample"
  #   container_name       = "tfstate"
  #   key                  = "storage-account.tfstate"
  # }
  #
  # For Terraform Cloud, use:
  #
  # cloud {
  #   organization = "my-org"
  #   workspaces {
  #     name = "azure-storage-account"
  #   }
  # }
  # -------------------------------------------------------------------
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }

    # Storage account-level features can be configured here in the
    # future (e.g., data-lake, virtual-network-rules). The
    # lifecycle.prevent_destroy meta-arg is applied per-resource in
    # main.tf to safeguard the storage account itself.
    storage {}
  }

  # Subscription ID can be passed via ARM_SUBSCRIPTION_ID env var or tfvars.
  # We do NOT hardcode it here - it must come from the environment.
  subscription_id = var.subscription_id
}
