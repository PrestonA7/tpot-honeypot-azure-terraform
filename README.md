# Automated T-Pot Honeypot on Azure (Terraform)

**🎥 Watch me build this:** [Video walkthrough](ADD_YOUR_VIDEO_LINK_HERE)
**📄 Full write-up:** [Research paper from the original manual build (CS 468)](honeypot-research-paper.pdf)
One command builds a full [T-Pot](https://github.com/telekom-security/tpotce) honeypot on Azure. One command tears it down. In its first 24 hours, the rebuilt honeypot caught **176,000+ attacks**.

## Overview

**The problem:** I first built this honeypot by hand for my cybersecurity class (CS 468). It took hours of trial and error, and when I deleted the resource group to save money, the whole setup was gone.

**What this does:** the entire build now lives in code. `terraform apply` creates the network, firewall and VM, and cloud-init installs T-Pot on first boot with no manual steps. `terraform destroy` removes everything, so I only pay while it's collecting data.

## Architecture

![Architecture diagram](architecture.drawio.png)

| Resource | Name | Key settings |
|---|---|---|
| Resource group | `rg-tpot` | Denmark East |
| Virtual network | `vnet-tpot` | 10.0.0.0/16 |
| Subnet | `snet-tpot` | 10.0.1.0/24 |
| Public IP | `pip-tpot` | Static, Standard SKU |
| Network interface | `nic-tpot` | Dynamic private IP, linked to the public IP |
| Network security group | `nsg-tpot` | Rules below |
| Virtual machine | `vm-tpot` | Standard_B4s_v2 (4 vCPU, 16 GB RAM), Ubuntu 26.04, 160 GB StandardSSD, SSH key only |
| Auto-shutdown | optional | Off by default (not offered in Denmark East) |

**Firewall rules (NSG):**

| Priority | Rule | Ports | Source | Action |
|---|---|---|---|---|
| 210 | AdminAllow | 64294-64297 | My allowlisted IPs | Allow |
| 300 | BlockAdminPorts | 64294-64297 | Any | Deny |
| 400 | AllowAllElse | 0-65535 | Any | Allow |

Every port except the admin range is open on purpose, so attackers find the honeypots. After install, T-Pot moves real SSH to port 64295, and port 22 becomes the Cowrie SSH honeypot.

## Files

| File | What it does |
|---|---|
| `providers.tf` | Azure provider and subscription |
| `variables.tf` | Settings: region, VM size, disk, admin IPs, web login |
| `network.tf` | Resource group, VNet, subnet, public IP, NIC |
| `security.tf` | NSG and firewall rules |
| `vm.tf` | The VM, plus optional auto-shutdown |
| `cloud-init.yaml` | Installs T-Pot (Hive) unattended on first boot, then reboots |
| `outputs.tf` | Prints the IP, SSH commands and web UI link |

## Rebuild it yourself

**You need:** Terraform, the Azure CLI, an Azure subscription and an SSH key (`ssh-keygen -t ed25519`).

1. Clone the repo and sign in to Azure:
   ```bash
   git clone https://github.com/PrestonA7/tpot-honeypot-azure-terraform.git
   cd tpot-honeypot-azure-terraform
   az login
   ```
2. Copy `terraform.tfvars.example` to `terraform.tfvars` and fill in your subscription ID, your IP (with `/32`) and a web login. Use only letters, numbers, `-` and `_` in the password.
3. Build it:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```
4. Wait about 15 to 30 minutes for T-Pot to install and reboot.
5. Open the `web_ui` link from the outputs and log in. SSH in with the `ssh_after_install` command.
6. Tear it down when you're done collecting:
   ```bash
   terraform destroy
   ```

## Problems I hit

- **Wrong default subscription:** my account defaulted to a school subscription, not Azure for Students.
- **Region policy:** my student subscription only allowed 5 regions, and the region from the class guide was blocked.
- **VM capacity:** `SkuNotAvailable` and `QuotaExceeded` errors across 15+ VM sizes before Standard_B4s_v2 deployed in Denmark East.
- **OS version:** the T-Pot installer required Ubuntu 26.04, not 24.04.
- **Auto-shutdown:** Azure doesn't offer it in Denmark East, so I made it a toggle and stop the VM myself.

## What I'd improve next

- Ship the attack logs to AWS (S3 + Lambda) for long-term storage and a daily summary email
- Add a budget alert in Terraform for cost visibility
- Deploy through a GitHub Actions pipeline instead of from my laptop
- Store Terraform state remotely instead of on my machine
