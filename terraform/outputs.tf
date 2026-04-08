output "vm_public_ip" {
  description = "Public IP address of the VM"
  value       = azurerm_public_ip.public_ip.ip_address
}

output "ssh_command" {
  description = "SSH command to connect to the VM"
  value       =  "ssh ${var.admin_username}@${azurerm_public_ip.public_ip.ip_address} -i ${var.public_key_path}"
}
