resource "azurerm_resource_group" "tpot" {
  name     = "rg-${var.prefix}"
  location = var.location
}

resource "azurerm_virtual_network" "tpot" {
  name                = "vnet-${var.prefix}"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.tpot.location
  resource_group_name = azurerm_resource_group.tpot.name
}

resource "azurerm_subnet" "tpot" {
  name                 = "snet-${var.prefix}"
  resource_group_name  = azurerm_resource_group.tpot.name
  virtual_network_name = azurerm_virtual_network.tpot.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "tpot" {
  name                = "pip-${var.prefix}"
  location            = azurerm_resource_group.tpot.location
  resource_group_name = azurerm_resource_group.tpot.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "tpot" {
  name                = "nic-${var.prefix}"
  location            = azurerm_resource_group.tpot.location
  resource_group_name = azurerm_resource_group.tpot.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.tpot.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.tpot.id
  }
}