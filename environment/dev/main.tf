module "rg" {
  source   = "../../modules/azurerm_rg"
  rg_name  = "rg-logi"
  location = "centralindia"
}

module "vnet" {
  depends_on          = [module.rg]
  source              = "../../modules/azurerm_vnet"
  vnet_name           = "V-Net"
  location            = "centralindia"
  resource_group_name = "rg-logi"
  address_space       = ["10.0.0.0/16"]
}

module "subnet" {
  depends_on           = [module.vnet]
  source               = "../../modules/azurerm_subnet"
  subnet_name          = "Application-subnet"
  resource_group_name  = "rg-logi"
  virtual_network_name = "V-Net"
  address_prefixes     = ["10.0.0.0/24"]
}

module "subnet1" {
  depends_on           = [module.vnet]
  source               = "../../modules/azurerm_subnet"
  subnet_name          = "Jump-subnet"
  resource_group_name  = "rg-logi"
  virtual_network_name = "V-Net"
  address_prefixes     = ["10.0.1.0/24"]
}

module "nic" {
  depends_on            = [module.subnet]
  source                = "../../modules/azurerm_nic"
  nic_name              = "vm-1-nic"
  location              = "centralindia"
  resource_group_name   = "rg-logi"
  ip_configuration_name = "configuration1"
  subnet_name           = "Application-subnet"
  virtual_network_name  = "V-Net"
}

module "nic1" {
  depends_on            = [module.subnet]
  source                = "../../modules/azurerm_nic"
  nic_name              = "vm-2-nic"
  location              = "centralindia"
  resource_group_name   = "rg-logi"
  ip_configuration_name = "configuration2"
  subnet_name           = "Application-subnet"
  virtual_network_name  = "V-Net"
}

module "nic2" {
  depends_on            = [module.subnet1]
  source                = "../../modules/azurerm_nic"
  nic_name              = "jump-nic"
  location              = "centralindia"
  resource_group_name   = "rg-logi"
  ip_configuration_name = "configuration3"
  subnet_name           = "Jump-subnet"
  virtual_network_name  = "V-Net"
  pip_name              = "jump-pip"
}

module "nsg" {
  depends_on              = [module.rg]
  source                  = "../../modules/azurerm_nsg"
  nsg_name                = "vm-1-network-security-group"
  location                = "centralindia"
  resource_group_name     = "rg-logi"
  security_rule_name      = "test1"
  destination_port_ranges = ["22", "80"]
}

module "nsg1" {
  depends_on              = [module.rg]
  source                  = "../../modules/azurerm_nsg"
  nsg_name                = "vm-2-network-security-group"
  location                = "centralindia"
  resource_group_name     = "rg-logi"
  security_rule_name      = "test2"
  destination_port_ranges = ["22", "80"]
}

module "nsg2" {
  depends_on              = [module.rg]
  source                  = "../../modules/azurerm_nsg"
  nsg_name                = "jump-vm-network-security-group"
  location                = "centralindia"
  resource_group_name     = "rg-logi"
  security_rule_name      = "test3"
  destination_port_ranges = ["22"]
}

module "vm" {
  depends_on          = [module.nic]
  source              = "../../modules/azurerm_vm"
  vm_name             = "vm1"
  resource_group_name = "rg-logi"
  location            = "centralindia"
  os_disk_name        = "vm-1-os-disk"
  nic_name            = "vm-1-nic"
  keyvault_name       = "key-vault0002"
  key_vault_rg        = "rg-key-vault"
  username_secret_key = "vm-1-username-secret-key"
  pwd_secret_key      = "vm-1-pwd-secret-key"
  custom_data = base64encode(<<EOT
#!/bin/bash
sudo apt update -y
sudo apt install -y nginx
sudo systemctl enable nginx
sudo systemctl start nginx
EOT
  )
}

module "vm1" {
  depends_on          = [module.nic1]
  source              = "../../modules/azurerm_vm"
  vm_name             = "vm2"
  resource_group_name = "rg-logi"
  location            = "centralindia"
  os_disk_name        = "vm-2-os-disk"
  nic_name            = "vm-2-nic"
  keyvault_name       = "key-vault0002"
  key_vault_rg        = "rg-key-vault"
  username_secret_key = "vm-2-username-secret-key"
  pwd_secret_key      = "vm-2-pwd-secret-key"
  custom_data = base64encode(<<EOT
#!/bin/bash
sudo apt update -y
sudo apt install -y nginx
sudo systemctl enable nginx
sudo systemctl start nginx
EOT
  )
}

module "vm2" {
  depends_on          = [module.nic2]
  source              = "../../modules/azurerm_vm"
  vm_name             = "jump-vm"
  resource_group_name = "rg-logi"
  location            = "centralindia"
  os_disk_name        = "jump-vm-os-disk"
  nic_name            = "jump-nic"
  keyvault_name       = "key-vault0002"
  key_vault_rg        = "rg-key-vault"
  username_secret_key = "jump-vm-username-secret-key"
  pwd_secret_key      = "jump-vm-pwd-secret-key"
}

module "pip" {
  depends_on          = [module.rg]
  source              = "../../modules/azurerm_pip"
  pip_name            = "jump-pip"
  location            = "centralindia"
  resource_group_name = "rg-logi"
}
