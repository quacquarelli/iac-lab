include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "${dirname(find_in_parent_folders("root.hcl"))}/../modules//key_vault"
}

# Solo ordine di esecuzione: il resource group viene creato prima.
# Il nome del RG arriva da root.hcl, quindi il plan funziona anche se il RG non esiste ancora.
dependencies {
  paths = ["../rg-common"]
}

inputs = {
  # 3-24 caratteri, univoco in tutto Azure
  name                = "kv-${include.root.locals.prefix}-${include.root.locals.env}"
  resource_group_name = include.root.locals.rg_name
}
