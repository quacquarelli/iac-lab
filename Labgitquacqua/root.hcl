# Configurazione comune a tutti i moduli: nomi, backend dello state e provider.
# Struttura attesa: <cartella-subscription>/<progetto>/<environment>/<modulo>/terragrunt.hcl
# (questa cartella ha il nome della subscription Azure: un root.hcl per subscription)

locals {
  parts    = split("/", path_relative_to_include())
  project  = local.parts[0]
  env      = local.parts[1]
  prefix   = get_env("LAB_PREFIX")
  location = get_env("LAB_LOCATION", "italynorth")

  subscription_id = get_env("ARM_SUBSCRIPTION_ID")
  tenant_id       = get_env("ARM_TENANT_ID")

  # Nomi condivisi tra i moduli: calcolati qui, non letti dagli output di altri moduli
  name_suffix  = "${local.prefix}-${local.project}-${local.env}" # es. labgitquacqua-demo-dev
  name_compact = replace(local.name_suffix, "-", "")             # per i nomi senza trattini (storage)
  rg_name      = "rg-${local.name_suffix}"
  rg_id        = "/subscriptions/${local.subscription_id}/resourceGroups/${local.rg_name}"

  # Import di risorse create a mano: se nella cartella del modulo esiste imports.hcl,
  # le sue voci diventano blocchi "import" (vedi generate "imports" sotto).
  imports = try(read_terragrunt_config("${get_terragrunt_dir()}/imports.hcl").locals.imports, {})

  tags = {
    environment = local.env
    project     = local.project
    managed_by  = "terragrunt"
  }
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

# Provider azapi: lo usano tutti i moduli AVM. Le credenziali arrivano dalle variabili ARM_*.
generate "provider_azapi" {
  path      = "provider_azapi.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOT
provider "azapi" {
  # I resource provider si registrano a mano sulla subscription
  skip_provider_registration = true
}
EOT
}

# Blocchi import generati da imports.hcl (solo se il file esiste nella cartella del modulo).
# Il plan mostra "will be imported"; l'apply, dopo l'approvazione, porta la risorsa nello state.
generate "imports" {
  path      = "imports.tf"
  if_exists = "overwrite_terragrunt"
  disable   = length(local.imports) == 0
  contents = join("\n", [
    for address, id in local.imports : "import {\n  to = ${address}\n  id = \"${id}\"\n}\n"
  ])
}
