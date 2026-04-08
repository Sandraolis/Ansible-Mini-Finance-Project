# 🚀 Mini Finance App Deployment (Terraform + Ansible on Azure)

This project demonstrates a complete end-to-end DevOps workflow using:

Terraform → Infrastructure provisioning
Ansible → Configuration management & deployment
Azure → Cloud platform
Nginx → Web server

The goal was to provision a VM, configure it, deploy a web application, and verify it automatically.

``` bash
📁 Project Structure
mini-finance/
├─ terraform/
│  ├─ providers.tf
│  ├─ main.tf
│  └─ variables.tf
├─ ansible/
│  ├─ inventory.ini
│  └─ site.yml
└─ README.md
```

## 🏗️ Terraform — Infrastructure Setup

This project provisions a complete Azure environment:

🔹 Resources Created
- Resource Group → rg-mini-finance
- Virtual Network → 10.0.0.0/16
- Subnet → 10.0.1.0/24
- Network Security Group:
Allow SSH (22)
Allow HTTP (80)
- Ubuntu 22.04 Virtual Machine:
- Size → Standard_B1s
- Public IP assigned
- SSH key authentication (no passwords)

🔹 Output
output "public_ip" {
  value = azurerm_linux_virtual_machine.main.public_ip_address
}

``` bash
▶️ Run Terraform
terraform init
terraform plan
terraform apply
```

## 🔐 Passwordless SSH Configuration

After provisioning, connect to the VM:

ssh <admin_user>@<public_ip>

Or test:

ssh <admin_user>@<public_ip> "hostname"

## ✅ Must connect without password (SSH key-based authentication)

## ⚙️ Ansible — Configuration & Deployment

🔹 Inventory File

`ansible/inventory.ini`

[web]
<public_ip>

[web:vars]
ansible_user=<admin_user>
ansible_ssh_private_key_file=~/.ssh/id_ed25519

## 📜 Multi-Playbook (site.yml)

This playbook contains 3 plays:

``` bash
🔹 Play 1 — Install & Configure Nginx
Target: web
Update apt cache
Install:
nginx
git
Ensure nginx is:
started
enabled
🔹 Play 2 — Deploy Mini Finance App

Clone repository:

https://github.com/pravinmishraaws/mini_finance

Copy files to:

/var/www/html/

Set ownership:

www-data:www-data
Reload Nginx via handler when changes occur
🔹 Play 3 — Verify Deployment
Target: localhost

Use uri module to check:

http://<public_ip>

Ensure:

status_code = 200
```

## ▶️ Run Ansible
cd ansible/
ansible-playbook -i inventory.ini site.yml

 End-to-End Test

Open your browser:

http://<public_ip>

✅ You should see the Mini Finance App UI
