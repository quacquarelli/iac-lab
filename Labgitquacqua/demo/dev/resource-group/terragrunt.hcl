# Resource group, con il modulo pubblico Azure Verified Modules (AVM).
# Documentazione: https://github.com/Azure/terraform-azurerm-avm-res-resources-resourcegroup
terraform {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-resources-resourcegroup.git//?ref=v0.5.0"
}

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

# Variabili della risorsa: si cambiano qui.
# I valori comuni (prefisso, progetto, environment, regione, tag) arrivano da root.hcl.
locals {
  root = include.root.locals

  name     = local.root.rg_name  # rg-<prefisso>-<progetto>-<env>
  location = local.root.location # regione da config/<env>.env
  tags = merge(local.root.tags, {
    # tag aggiuntivi solo per questa risorsa, es. owner = "<nome>"
  })
}

inputs = {
  name             = local.name
  location         = local.location
  tags             = local.tags
  enable_telemetry = false
}
