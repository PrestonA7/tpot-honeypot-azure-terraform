variable "subscription_id" {
  description = "Azure for Students subscription ID"
  type        = string
}

variable "location" {
  description = "Region allowed by the student subscription policy"
  type        = string
  default     = "denmarkeast"
}

variable "prefix" {
  description = "Name prefix for every resource"
  type        = string
  default     = "tpot"
}

variable "vm_size" {
  description = "4 vCPU, 16 GB RAM, the only size that deployed in the manual build"
  type        = string
  default     = "Standard_B4s_v2"
}

variable "os_disk_size_gb" {
  type    = number
  default = 160
}

variable "admin_username" {
  type    = string
  default = "tpot_admin"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/id_ed25519.pub"
}

variable "admin_ips" {
  description = "IP ranges allowed to reach the T-Pot admin ports (64294-64297)"
  type        = list(string)
}

variable "tpot_web_user" {
  description = "Login for the T-Pot web UI (Kibana, attack map)"
  type        = string
}

variable "tpot_web_password" {
  description = "Password for the T-Pot web UI"
  type        = string
  sensitive   = true
}

variable "enable_auto_shutdown" {
  description = "Shut the VM down nightly to save credit. Turn off while collecting multi-day data."
  type        = bool
  default     = true
}

variable "shutdown_time" {
  description = "Daily shutdown time, 24h format, Eastern"
  type        = string
  default     = "0200"
}