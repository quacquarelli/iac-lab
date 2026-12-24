# VM Ubuntu di prova, la piu' piccola possibile (modulo pubblico AVM, basato su azapi).
# Documentazione: https://github.com/Azure/terraform-azurerm-avm-res-compute-virtualmachine
# Nessun IP pubblico: il login si fa dalla Serial console del portale (boot diagnostics attivo).
terraform {
  source = "git::https://github.com/Azure/terraform-azurerm-avm-res-compute-virtualmachine.git//?ref=v0.23.0"
  before_hook "rimuovi_import_migrazione" {
    commands = ["init", "validate", "plan", "apply", "destroy"]
    execute  = ["sed", "-i", "/^import {/,/^}/d", "main.authentication.tf"]
  }
}

include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

# Resource group: ID, nome e region.
dependency "resource_group" {
  config_path = "${get_terragrunt_dir()}/../resource-group"

  mock_outputs = {
    resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock"
    name        = "mock"
    location    = "italynorth"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
}

# Rete: ID della subnet in cui mettere la scheda di rete della VM.
dependency "network" {
  config_path = "${get_terragrunt_dir()}/../network"

  mock_outputs = {
    subnets = {
      vm = {
        resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock/providers/Microsoft.Network/virtualNetworks/mock/subnets/mock"
      }
    }
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
}

# Variabili della risorsa: si cambiano qui.
locals {
  root = include.root.locals

  name     = "vm-quacqua-lab-prod"
  size     = "Standard_D2als_v7" # 1 vCPU, 1 GB RAM: inclusa nell'offerta gratuita (750 ore/mese)
  username = "labadmin"
  # La password NON e' nel codice: arriva dal secret GitHub VM_ADMIN_PASSWORD,
  # che il workflow passa come variabile d'ambiente. Se manca, Terragrunt si ferma.
  password = get_env("VM_ADMIN_PASSWORD")

  tags = merge(local.root.tags, {
    # tag aggiuntivi solo per questa risorsa
  })
}

inputs = {
  name                = local.name
  resource_group_name = dependency.resource_group.outputs.name
  parent_id           = dependency.resource_group.outputs.resource_id
  location            = dependency.resource_group.outputs.location
  zone                = null # nessuna availability zone
  tags                = local.tags

  os_type  = "Linux"
  sku_size = local.size
  source_image_reference = {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
  os_disk = {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS" # HDD standard, il disco meno costoso
    disk_size_gb         = 30             # minimo dell'immagine Ubuntu
    delete_option        = "Delete"       # il disco si cancella insieme alla VM
  }

  account_credentials = {
    admin_credentials = {
      username                           = local.username
      password                           = local.password
      generate_admin_password_or_ssh_key = false
    }
    password_authentication_disabled = false # login con utente e password
  }

  network_interfaces = {
    nic = {
      name = "nic-${local.name}"
      ip_configurations = {
        ipconfig = {
          name                          = "ipconfig1"
          private_ip_subnet_resource_id = dependency.network.outputs.subnets["vm"].resource_id
        }
      }
    }
  }

  boot_diagnostics           = true  # serve alla Serial console (storage gestito da Azure)
  encryption_at_host_enabled = false # richiederebbe una feature da registrare sulla subscription

  enable_telemetry = false
}