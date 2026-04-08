variable "resource_group_name" {
  type        = string
  description = "The name of the resource group to create."
  default     = "rg-finance-lab"
}

variable "location" {
  type        = string
  description = "The Azure region to deploy resources in."
  default     = "centralus"
}

variable "admin_username" {
  type        = string
  description = "The username for the admin user."
  default     = "azureuser"
}

variable "public_key_path" {
  default = "/mnt/c/Users/droyal/.ssh/id_rsa.pub"
  description = "The path to the public SSH key to use for authentication."
  type        = string 
}

variable "vm_sku" {
  description = "vm size to use for all virtual machines."
  default     = "Standard_D2s_v3"
  type        = string 
}
