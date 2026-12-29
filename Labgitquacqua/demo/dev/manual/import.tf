import {
  id = "/subscriptions/${var.subscription_id}/resourceGroups/rg-quacqua-manual"
  to = azurerm_resource_group.res-1
}
import {
  id = "/subscriptions/${var.subscription_id}/resourceGroups/rg-quacqua-manual/providers/Microsoft.Network/networkSecurityGroups/testnsglab"
  to = azurerm_network_security_group.res-1
}
import {
  id = "/subscriptions/${var.subscription_id}/resourceGroups/rg-quacqua-manual/providers/Microsoft.Network/virtualNetworks/testvnetlab"
  to = azurerm_virtual_network.res-1
}
import {
  id = "/subscriptions/${var.subscription_id}/resourceGroups/rg-quacqua-manual/providers/Microsoft.Network/virtualNetworks/testvnetlab/subnets/default"
  to = azurerm_subnet.res-1
}
