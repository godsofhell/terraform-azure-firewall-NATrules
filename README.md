# Azure Firewall with NAT Rules - Terraform Infrastructure

This Terraform project deploys a complete Azure infrastructure with Azure Firewall, including NAT rules for port forwarding, application rules for outbound filtering, and forced tunneling through the firewall for all VM internet traffic.

## 📋 Table of Contents

- [Architecture Overview](#architecture-overview)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Resources Created](#resources-created)
- [Configuration](#configuration)
- [Usage](#usage)
- [Firewall Rules](#firewall-rules)
- [Networking Flow](#networking-flow)
- [Outputs](#outputs)
- [Customization](#customization)

## 🏗️ Architecture Overview

```
                    Internet
                        │
                        ▼
              ┌─────────────────┐
              │  Public IP      │
              │  (Firewall IP)  │
              └────────┬────────┘
                       │
              ┌────────▼────────┐
              │ Azure Firewall  │
              │  Standard SKU   │
              │                 │
              │  NAT Rules:     │
              │  - Port 4001    │
              │  - Port 4002    │
              └────────┬────────┘
                       │
         ┌─────────────┼─────────────┐
         │             │             │
         ▼             ▼             ▼
    Web Subnet    App Subnet    Firewall Subnet
    10.0.0.0/24   10.0.1.0/24   10.0.10.0/24
         │             │
         ▼             ▼
    Web VM (22)   App VM (22)
    10.0.0.x      10.0.1.x
```

### Traffic Flow:
1. **Inbound**: Internet → Firewall Public IP (port 4001/4002) → NAT → VMs (port 22)
2. **Outbound**: VMs → Route Table → Firewall → Internet (filtered by application rules)

## ✨ Features

- **Azure Firewall Standard** with policy-based rules
- **NAT Rules (DNAT)** for inbound port forwarding
- **Application Rules** for outbound URL filtering
- **Forced Tunneling** - all VM internet traffic routes through firewall
- **Modular Design** with reusable Terraform modules
- **Storage Account** for VM custom scripts
- **Network Security Groups** with customizable rules
- **Dynamic Configuration** using locals for nested data structures

## 📦 Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli) installed and authenticated
- Azure subscription with appropriate permissions
- Basic understanding of Azure networking and Terraform

### Authentication

```bash
# Login to Azure
az login

# Set the subscription (if you have multiple)
az account set --subscription "YOUR_SUBSCRIPTION_ID"
```

## 📁 Project Structure

```
.
├── main.tf                          # Root module orchestration
├── variables.tf                     # Root variable declarations
├── terraform.tfvars                 # Variable values (customize here)
├── locals.tf                        # Local values for data transformation
├── providers.tf                     # Azure provider configuration
├── README.md                        # This file
│
└── modules/
    ├── general/
    │   └── resourcegroup/           # Resource group module
    │       ├── main.tf
    │       ├── variables.tf
    │       └── outputs.tf
    │
    ├── networking/
    │   ├── vnet/                    # Virtual network, subnets, NICs
    │   │   ├── main.tf
    │   │   ├── variables.tf
    │   │   └── output.tf
    │   │
    │   └── Firewall/                # Azure Firewall with rules
    │       ├── main.tf
    │       ├── variables.tf
    │       └── outputs.tf
    │
    ├── Compute/
    │   └── VirtualMachines/         # Linux VMs
    │       ├── main.tf
    │       ├── variables.tf
    │       ├── outputs.tf
    │       └── install_web.sh       # Custom script
    │
    └── storage/
        └── azurestorage/            # Storage account & blobs
            ├── main.tf
            ├── variables.tf
            └── outputs.tf
```

## 🔧 Resources Created

### Core Infrastructure
- **Resource Group**: `app-grp` in UK South
- **Virtual Network**: `app01-network` (10.0.0.0/16)
  - Web Subnet: 10.0.0.0/24
  - App Subnet: 10.0.1.0/24
  - Azure Firewall Subnet: 10.0.10.0/24

### Firewall Components
- **Azure Firewall**: Standard SKU, VNet-based
- **Firewall Policy**: Container for rule collections
- **Public IP**: Static Standard SKU for firewall
- **Route Table**: Forces all VM traffic through firewall
- **NAT Rules**: Port forwarding (4001→22, 4002→22)
- **Application Rules**: Outbound URL filtering

### Compute & Storage
- **Virtual Machines**: 2 Linux VMs (web and app)
- **Network Interfaces**: One per VM with dynamic IPs
- **Network Security Groups**: Port 22 and 80 allowed
- **Storage Account**: For custom scripts (install_web.sh)

## ⚙️ Configuration

### terraform.tfvars

The main configuration file where you customize your deployment:

```hcl
resource_group_name = "app-grp"
location = "UK South"

# Network environment (nested structure)
environment = {
  "app01-network" = {
    virtual_network_address_space = "10.0.0.0/16"
    subnets = {
      web = {
        subnet_address_prefix = "10.0.0.0/24"
        network_interfaces = [
          {
            name                 = "web-interface-01"
            virtual_machine_name = "webvm01"
            script_name          = "install_web.sh"
          }
        ]
      }
      app = {
        subnet_address_prefix = "10.0.1.0/24"
        network_interfaces = [
          {
            name                 = "app-interface-01"
            virtual_machine_name = "appvm01"
            script_name          = "install_web.sh"
          }
        ]
      }
    }
  }
}

# Firewall NAT rules (inbound port forwarding)
firewall_NAT_rules = {
  "web-interface-01" = {
    destination_port_number = 4001  # Internet:4001 → VM:22
  }
  "app-interface-01" = {
    destination_port_number = 4002  # Internet:4002 → VM:22
  }
}

# Firewall application rules (outbound filtering)
firewall_application_rules = {
  "web-interface-01" = {
    allow_urls = "www.microsoft.com"
  }
  "app-interface-01" = {
    allow_urls = "www.github.com"
  }
}
```

### locals.tf

Transforms the nested `environment` variable into flat lists for module consumption:

- `virtual_network_details`: Virtual network configurations
- `subnet_details`: Subnet configurations
- `network_interface_details`: NIC configurations
- `virtual_machine_details`: VM configurations with scripts

**Important**: The keys in `firewall_NAT_rules` and `firewall_application_rules` **must match** the network interface names exactly!

## 🚀 Usage

### 1. Clone and Navigate

```bash
cd "c:\Terraform\Azure Firewall"
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Review the Plan

```bash
terraform plan
```

### 4. Apply Configuration

```bash
terraform apply
```

Type `yes` when prompted.

### 5. Deployment Time

Expect approximately **10-15 minutes** for full deployment.

### 6. Verify Deployment

```bash
# Get firewall public IP
terraform output

# Test NAT rule (SSH to web VM via port 4001)
ssh azureuser@<FIREWALL_PUBLIC_IP> -p 4001
```

### 7. Clean Up

```bash
terraform destroy
```

## 🔥 Firewall Rules

### NAT Rules (Inbound/DNAT)

| Rule Name              | Source      | Destination Port | Translated Address | Translated Port | Purpose                    |
|------------------------|-------------|------------------|--------------------|-----------------|----------------------------|
| allow web-interface-01 | 0.0.0.0/0   | 4001             | 10.0.0.x           | 22              | SSH to web VM              |
| allow app-interface-01 | 0.0.0.0/0   | 4002             | 10.0.1.x           | 22              | SSH to app VM              |

**Priority**: 300 (evaluated first)

### Application Rules (Outbound)

| Rule Name              | Source IP  | Allowed FQDN         | Protocols    | Purpose                        |
|------------------------|------------|----------------------|--------------|--------------------------------|
| allow web-interface-01 | 10.0.0.x   | www.microsoft.com    | HTTP, HTTPS  | Web VM can access Microsoft    |
| allow app-interface-01 | 10.0.1.x   | www.github.com       | HTTP, HTTPS  | App VM can access GitHub       |

**Priority**: 600 (evaluated after NAT rules)

### Rule Collection Group

- **Name**: firewall-rule-collection-group
- **Priority**: 500
- Contains both NAT and Application rule collections

## 🌐 Networking Flow

### Outbound Traffic (VM → Internet)

```
VM (10.0.x.x)
    ↓
Route Table (0.0.0.0/0 → Firewall)
    ↓
Azure Firewall (10.0.10.x)
    ↓
Application Rules Check
    ↓
Internet (if allowed by FQDN)
```

### Inbound Traffic (Internet → VM)

```
Internet
    ↓
Firewall Public IP:4001
    ↓
NAT Rule Match
    ↓
Translate to 10.0.0.x:22
    ↓
Web VM
```

### Route Table Configuration

- **Address Prefix**: 0.0.0.0/0 (all internet traffic)
- **Next Hop Type**: VirtualAppliance
- **Next Hop IP**: Firewall private IP (auto-assigned)
- **Applied To**: Web and App subnets

## 📤 Outputs

```bash
terraform output
```

Returns the private IP addresses of all network interfaces:

```json
{
  "web-interface-01": {
    "private_ip_address": "10.0.0.4"
  },
  "app-interface-01": {
    "private_ip_address": "10.0.1.4"
  }
}
```

## 🎨 Customization

### Add More VMs

Edit `terraform.tfvars`:

```hcl
environment = {
  "app01-network" = {
    subnets = {
      web = {
        network_interfaces = [
          { name = "web-interface-01", ... },
          { name = "web-interface-02", ... }  # Add new VM
        ]
      }
    }
  }
}
```

### Add NAT Rules for New VMs

```hcl
firewall_NAT_rules = {
  "web-interface-01" = { destination_port_number = 4001 }
  "web-interface-02" = { destination_port_number = 4003 }  # New rule
}
```

**Remember**: Keys must match network interface names exactly!

### Change Firewall SKU to Premium

Edit `modules/networking/Firewall/main.tf`:

```hcl
resource "azurerm_firewall" "firewall" {
  sku_tier = "Premium"  # Enables TLS inspection, IDPS
}
```

### Modify Network Security Rules

Edit `terraform.tfvars`:

```hcl
network_security_group_rules = [
  { priority = 300, destination_port_range = "22" },
  { priority = 310, destination_port_range = "80" },
  { priority = 320, destination_port_range = "443" }  # Add HTTPS
]
```

### Add Network Rules to Firewall

Edit `modules/networking/Firewall/main.tf`:

```hcl
network_rule_collection {
  name     = "network_rule_collection1"
  priority = 400
  action   = "Allow"
  rule {
    name                  = "allow-dns"
    protocols             = ["UDP"]
    source_addresses      = ["10.0.0.0/16"]
    destination_addresses = ["*"]
    destination_ports     = ["53"]
  }
}
```

## 🔍 Key Concepts

### Dynamic Blocks

The firewall module uses `dynamic` blocks to create multiple rules from a map:

```hcl
dynamic "rule" {
  for_each = var.firewall_NAT_rules
  content {
    name = "allow ${rule.key}"  # Uses rule.key, not each.key
    destination_ports = [rule.value.destination_port_number]
  }
}
```

**Why `rule.key` instead of `each.key`?**  
When using `dynamic` blocks, the iterator name comes from the block label (`dynamic "rule"`), not from `each`.

### Forced Tunneling

All VM subnets have a route table that sends `0.0.0.0/0` (all internet traffic) to the firewall as the next hop. This ensures:
- ✅ Centralized traffic inspection
- ✅ Consistent security policies
- ✅ Logging of all internet access
- ❌ VMs cannot bypass the firewall

### Module Dependencies

```
resourcegroup
    ├── network (depends on resourcegroup)
    ├── storage (depends on resourcegroup)
    ├── VirtualMachines (depends on network, storage)
    └── firewall (depends on network)
```

## 🐛 Troubleshooting

### Error: Container does not exist

**Cause**: Blob upload attempted before container creation.

**Solution**: Ensure `depends_on` is set in the blob resource:

```hcl
resource "azurerm_storage_blob" "blobs" {
  depends_on = [azurerm_storage_container.container]
}
```

### Error: Invalid index - key not found

**Cause**: Firewall rule keys don't match network interface names.

**Solution**: Ensure exact key matching:
- `firewall_NAT_rules` keys = network interface names
- Check for hyphens, capitalization, etc.

### Error: Firewall subnet name invalid

**Cause**: Azure Firewall requires a subnet named exactly `AzureFirewallSubnet`.

**Solution**: Do not change the subnet name in `modules/networking/Firewall/main.tf`.

### VMs can't reach internet

**Check**:
1. Route table is associated with VM subnets
2. Application rules allow the destination FQDN
3. Firewall has a public IP and is running

## 📚 Additional Resources

- [Azure Firewall Documentation](https://learn.microsoft.com/en-us/azure/firewall/)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure Firewall Rule Processing](https://learn.microsoft.com/en-us/azure/firewall/rule-processing)
- [Forced Tunneling](https://learn.microsoft.com/en-us/azure/firewall/forced-tunneling)

## 📝 License

This project is provided as-is for educational and demonstration purposes.

## 👤 Author

Created as a Terraform demonstration for Azure Firewall with NAT rules and forced tunneling.

---

**Note**: Remember to review and adjust the configuration in `terraform.tfvars` before deployment to match your requirements!
