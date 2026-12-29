resource "azurerm_resource_group" "res-1" {
  location = "italynorth"
  name     = "rg-quacqua-manual"
}
resource "azurerm_network_security_group" "res-1" {
  location            = "italynorth"
  name                = "testnsglab"
  resource_group_name = azurerm_resource_group.res-1.name
}
resource "azurerm_virtual_network" "res-1" {
  address_space       = ["10.0.0.0/24"]
  location            = "italynorth"
  name                = "testvnetlab"
  resource_group_name = azurerm_resource_group.res-1.name
}
resource "azurerm_subnet" "res-1" {
  address_prefixes                = ["10.0.0.0/28"]
  default_outbound_access_enabled = false
  name                            = "default"
  resource_group_name             = azurerm_resource_group.res-1.name
  virtual_network_name            = "testvnetlab"
  depends_on = [
    azurerm_virtual_network.res-1,
  ]
}
