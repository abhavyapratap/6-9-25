variable "vm_name" {}
variable "resource_group_name" {}
variable "location" {}
variable "os_disk_name" {}
variable "nic_name" {}
variable "keyvault_name" {}
variable "key_vault_rg" {}
variable "username_secret_key" {}
variable "pwd_secret_key" {}
variable "custom_data" {
  default = null
}