# Storage account, con il modulo pubblico Azure Verified Modules (AVM, basato su azapi).
# Documentazione: https://github.com/Azure/terraform-azurerm-avm-res-storage-storageaccount
terraform {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-storage-storageaccount.git//?ref=v0.11.2"
}

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

# Resource group da cui prendere ID e region (output del modulo resource-group).
# Path assoluto: con "run --all" un path relativo puo' essere risolto male.
dependency "resource_group" {
  config_path = "${get_terragrunt_dir()}/../resource-group"

  # Valori finti solo per init/validate/plan. Al plan servono gli output veri:
  # se il resource group non e' ancora stato applicato, il plan si ferma
  # invece di salvare un piano con valori finti.
  mock_outputs = {
    resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock"
    name        = "mock"
    location    = "italynorth"
  }
    mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
}

# Variabili della risorsa: si cambiano qui.
locals {
  root = include.root.locals

  name = "stquacqualabdev" # 3-24 caratteri, minuscole e numeri, univoco in Azure
  tags = merge(local.root.tags, {
    # tag aggiuntivi solo per questa risorsa
  })
}

inputs = {
  name      = local.name
  parent_id = dependency.resource_group.outputs.resource_id # resource group dalla dependency
  location  = dependency.resource_group.outputs.location    # stessa region del resource group
  tags      = local.tags

  # Stesse impostazioni dello storage creato dal portale
  account_kind                  = "StorageV2"
  account_tier                  = "Standard"
  account_replication_type      = "LRS"
  account_sku_name              = "Standard_LRS"
  access_tier                   = "Hot"
  public_network_access_enabled = true
  network_rules = {
    default_action = "Allow" # "Enabled from all networks"
    bypass         = ["AzureServices"]
  }
  shared_access_key_enabled        = false
  allow_nested_items_to_be_public  = false
  cross_tenant_replication_enabled = false
  min_tls_version                  = "TLS1_2"
  https_traffic_only_enabled       = true

  enable_telemetry = false
}