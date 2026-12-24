resource "azurerm_network_security_group" "tpot" {
  name                = "nsg-${var.prefix}"
  location            = azurerm_resource_group.tpot.location
  resource_group_name = azurerm_resource_group.tpot.name
}

# Admin ports open only to trusted IPs
resource "azurerm_network_security_rule" "admin_allow" {
  name                        = "AdminAllow"
  priority                    = 210
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "64294-64297"
  source_address_prefixes     = var.admin_ips
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.tpot.name
  network_security_group_name = azurerm_network_security_group.tpot.name
}

# Everyone else is blocked from admin ports
resource "azurerm_network_security_rule" "admin_block" {
  name                        = "BlockAdminPorts"
  priority                    = 300
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "64294-64297"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.tpot.name
  network_security_group_name = azurerm_network_security_group.tpot.name
}

# Every other port is open on purpose so attackers hit the honeypots
resource "azurerm_network_security_rule" "allow_all_else" {
  name                        = "AllowAllElse"
  priority                    = 400
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "0-65535"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.tpot.name
  network_security_group_name = azurerm_network_security_group.tpot.name
}

resource "azurerm_network_interface_security_group_association" "tpot" {
  network_interface_id      = azurerm_network_interface.tpot.id
  network_security_group_id = azurerm_network_security_group.tpot.id
}