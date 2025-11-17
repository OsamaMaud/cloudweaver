output "vm_ids" {
  description = "Virtual machine IDs"
  value       = azurerm_virtual_machine.main[*].id
}

output "primary_network_interface_ids" {
  description = "Primary network interface IDs"
  value       = azurerm_network_interface.main[*].id
}

output "public_ip_addresses" {
  description = "Public IP addresses"
  value       = azurerm_public_ip.main[*].ip_address
}

output "private_ip_addresses" {
  description = "Private IP addresses"
  value       = azurerm_network_interface.main[*].private_ip_address
}

output "availability_set_id" {
  description = "Availability set ID"
  value       = azurerm_availability_set.main.id
}
