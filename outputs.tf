output "public_ip" {
  value = azurerm_public_ip.tpot.ip_address
}

output "ssh_before_install" {
  description = "Use this while T-Pot is still installing"
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.tpot.ip_address}"
}

output "ssh_after_install" {
  description = "T-Pot moves real SSH to 64295, port 22 becomes the Cowrie honeypot"
  value       = "ssh -p 64295 ${var.admin_username}@${azurerm_public_ip.tpot.ip_address}"
}

output "web_ui" {
  value = "https://${azurerm_public_ip.tpot.ip_address}:64297"
}