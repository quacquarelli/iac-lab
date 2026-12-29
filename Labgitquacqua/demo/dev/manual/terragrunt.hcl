# Codice generato da aztfexport (workflow Export Azure).
# Backend dello state e provider arrivano da root.hcl.
# Primo apply: i blocchi in import.tf portano le risorse nello state senza ricrearle.
# Dopo l'import, import.tf si puo' cancellare.
include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

# ID di subscription e tenant dai secret (via root.hcl), non scritti nel codice
inputs = {
  subscription_id = include.root.locals.subscription_id
  tenant_id       = include.root.locals.tenant_id
}
