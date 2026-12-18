# Configurazione comune a tutti i moduli: backend dello state e provider.
# Struttura attesa: live/<progetto>/<environment>/<modulo>/terragrunt.hcl

locals {
  parts    = split("/", path_relative_to_include())
  project  = local.parts[0]
  env      = local.parts[1]
  prefix   = get_env("LAB_PREFIX")
  location = get_env("LAB_LOCATION", "italynorth")

  # Nomi condivisi tra i moduli
  rg_name = "rg-${local.prefix}-${local.project}-${local.env}"
}

remote_state {
  backend = "azurerm"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    resource_group_name  = get_env("STATE_RG")
    storage_account_name = get_env("STATE_SA")
    container_name       = "tfstate"
    key                  = "${path_relative_to_include()}/terraform.tfstate"
    use_azuread_auth     = true
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_version = ">= 1.8"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  # I resource provider si registrano a mano sulla subscription: evita attese e permessi extra
  resource_provider_registrations = "none"
}
EOF
}

inputs = {
  location = local.location
  tags = {
    environment = local.env
    project     = local.project
    managed_by  = "terragrunt"
  }
}
