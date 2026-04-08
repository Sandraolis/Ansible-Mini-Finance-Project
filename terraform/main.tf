terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# Resource Group
resource "azurerm_resource_group" "rg-ansible" {
  name     = var.resource_group_name
  location = var.location
}

# Virtual Network
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-finance"
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = azurerm_resource_group.rg-ansible.name
}

# Subnets
resource "azurerm_subnet" "subnet" {
  name                 = "finance-subnet"
  resource_group_name  = azurerm_resource_group.rg-ansible.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

# Network Security Group

resource "azurerm_network_security_group" "network-security-group" {
  name                = "finance-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg-ansible.name

  security_rule {
    name                       = "Allow-SSH"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"  # Required to allow all source ports, as the source port can be any ephemeral port on the client side.
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }


  security_rule {
    name                       = "Allow-HTTP"
    priority                   = 1010
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"  # Required to allow all source ports, as the source port can be any ephemeral port on the client side.
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# Public IP Address
resource "azurerm_public_ip" "public_ip" {                                  
  name                = "finance-public-ip"
  resource_group_name = azurerm_resource_group.rg-ansible.name
  location            = var.location
  allocation_method   = "Static"
  sku                = "Standard"
}

# Network Interfaces
resource "azurerm_network_interface" "nic" {
  name                = "finance-nic"                             
  location            = var.location
  resource_group_name = azurerm_resource_group.rg-ansible.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.public_ip.id
  }
}


resource "azurerm_network_interface_security_group_association" "nsg-association" {
  network_interface_id      = azurerm_network_interface.nic.id
  network_security_group_id = azurerm_network_security_group.network-security-group.id
}



resource "azurerm_linux_virtual_machine" "vm" {
  name                            = "finance-vm"                           
  location                        = var.location
  size                            = var.vm_sku       
  admin_username                  = var.admin_username
  resource_group_name             = azurerm_resource_group.rg-ansible.name
  network_interface_ids           = [azurerm_network_interface.nic.id]
  disable_password_authentication = true


  admin_ssh_key {
    username   = var.admin_username
    public_key = file(var.public_key_path)
  }

  os_disk {
    caching              = "ReadWrite"
    name                 = "finance-osdisk" 
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  tags = {
    project = "finance-lab"
  }
}
