# Resource group, con il modulo pubblico Azure Verified Modules (AVM).
# Documentazione: https://github.com/Azure/terraform-azurerm-avm-res-resources-resourcegroup
terraform {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-resources-resourcegroup.git//?ref=v0.5.0"
}

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

inputs = {
  name             = include.root.locals.rg_name
  location         = include.root.locals.location
  tags             = include.root.locals.tags
  enable_telemetry = false
}
