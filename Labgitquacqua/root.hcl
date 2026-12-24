# Configurazione comune a tutti i moduli: nomi, backend dello state e provider.
# Struttura attesa: <cartella-subscription>/<progetto>/<environment>/<modulo>/terragrunt.hcl
# (questa cartella ha il nome della subscription Azure: un root.hcl per subscription)

locals {
  # ! ================================================================
  # ! SUBSCRIPTION: valori di questa subscription, validi per tutti i
  # ! progetti e gli environment sotto questa cartella.
  # ! ================================================================
  prefix   = "labgitquacqua" # prefisso dei nomi: solo minuscole e numeri
  location = "italynorth"    # regione di default
  state = {                  # storage dello state, creato a mano nella subscription
    resource_group_name  = "rg-labgitquacqua-tfstate"
    storage_account_name = "stlabgitquacquatf"
    container_name       = "tfstate"
  }

  # Progetto ed environment ricavati dal percorso: <progetto>/<environment>/<modulo>
  parts   = split("/", path_relative_to_include())
  project = local.parts[0]
  env     = local.parts[1]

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
    resource_group_name  = local.state.resource_group_name
    storage_account_name = local.state.storage_account_name
    container_name       = local.state.container_name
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
# Provider azurerm: per i moduli basati su azurerm (moduli interni, AVM meno recenti).
# Le credenziali arrivano dalle stesse variabili ARM_* del workflow (OIDC).
generate "provider_azurerm" {
  path      = "provider_azurerm.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOT
provider "azurerm" {
  features {}
  # I resource provider si registrano a mano sulla subscription
  resource_provider_registrations = "none"
  # Accesso ai dati degli storage con Entra ID (le chiavi di accesso sono disattivate)
  storage_use_azuread = true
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