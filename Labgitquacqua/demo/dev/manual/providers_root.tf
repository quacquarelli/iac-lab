# root.hcl genera anche il provider azapi: qui si dice da dove scaricarlo.
terraform {
  required_providers {
    azapi = {
      source = "azure/azapi"
    }
  }
}