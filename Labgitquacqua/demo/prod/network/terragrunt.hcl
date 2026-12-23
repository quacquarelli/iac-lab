# Virtual network con una subnet per la VM (modulo pubblico AVM, basato su azapi).
# Documentazione: https://github.com/Azure/terraform-azurerm-avm-res-network-virtualnetwork
terraform {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-network-virtualnetwork.git//?ref=v0.23.0"
}

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

# Resource group da cui prendere ID e region.
dependency "resource_group" {
  config_path = "${get_terragrunt_dir()}/../resource-group"

  # Valori finti usati solo finche' il resource group non esiste ancora:
  # il plan li mostra, l'apply rifa' il plan con gli output veri.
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

  name          = "vnet-quacqua-lab-prod"
  address_space = ["10.10.0.0/24"]
  subnet_vm     = "10.10.0.0/27" # 32 indirizzi, 27 utilizzabili (Azure ne riserva 5)
  tags = merge(local.root.tags, {
    # tag aggiuntivi solo per questa risorsa
  })
}

inputs = {
  name          = local.name
  parent_id     = dependency.resource_group.outputs.resource_id
  location      = dependency.resource_group.outputs.location
  address_space = local.address_space
  tags          = local.tags

  subnets = {
    vm = { # chiave usata dalla VM per trovare la subnet: outputs.subnets["vm"]
      name             = "snet-vm"
      address_prefixes = [local.subnet_vm]
    }
  }

  enable_telemetry = false
}