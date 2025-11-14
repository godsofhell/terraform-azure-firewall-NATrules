

resource "azurerm_public_ip" "firewallip" {
  name                = "firewallip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  sku_tier = "Regional"
}

resource "azurerm_subnet" "firewallsubnet" {
  name                 = "AzureFirewallSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = var.virtual_network_name
  address_prefixes     = ["10.0.10.0/24"]
}
//firewall policy to define rules and settings for the firewall, parent of firewall policy rule collection group
resource "azurerm_firewall_policy" "firewallpolicy"{
    name = "firewallpolicy"
  resource_group_name = var.resource_group_name
  location = var.location
}

resource "azurerm_firewall" "firewall" {
  name                = "testfirewall"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Standard"

  ip_configuration {
    name                 = "configuration"
    subnet_id            = azurerm_subnet.firewallsubnet.id
    public_ip_address_id = azurerm_public_ip.firewallip.id
  }
}
//firewall route table to manage routes through the firewall
resource "azurerm_route_table" "firewallroutetable" {
  name                = "firewall-route-table"
  location            = var.location
  resource_group_name = var.resource_group_name

  
}
//firewall route to route all traffic through the firewall
resource "azurerm_route" "firewallroute" {
  name                = "firewallroute"
  resource_group_name = var.resource_group_name
  route_table_name    = azurerm_route_table.firewallroutetable.name
  //address prefix is set to 0.0.0.0/0 to route all traffic through the firewall from azure VMs to internet
  address_prefix      = "0.0.0.0/0"
  next_hop_type       = "VirtualAppliance"
  next_hop_in_ip_address = azurerm_firewall.firewall.ip_configuration[0].private_ip_address
}
//subnet route table association to associate the route table with the subnets
resource "azurerm_subnet_route_table_association" "subnetassociation"  {
    for_each = toset(var.subnet_ids)
  subnet_id      = each.key
  route_table_id = azurerm_route_table.firewallroutetable.id
}

//firewall policy rule collection group to define rules for the firewall
resource "azurerm_firewall_policy_rule_collection_group" "rulecollectiongrp" {
  name               = "firewall-rule-collection-group"
  firewall_policy_id = azurerm_firewall_policy.firewallpolicy.id
  priority           = 500

//nat rule collection to define NAT rules for the firewall 
 nat_rule_collection {
    name     = "nat_rule_collection1"
    priority = 300
    action   = "Dnat"
    dynamic rule {
      for_each = var.firewall_NAT_rules
      content {
        //rule.key is used instead of each.key because dynamic block is used
      name                = "allow ${rule.key}"
      protocols           = ["TCP"]
      source_addresses    = ["0.0.0.0/0"]
      destination_address = "${azurerm_public_ip.firewallip.ip_address}"
      destination_ports   = [rule.value.destination_port_number]
      translated_address  = var.network_ip_addresses[rule.key].private_ip_address
      translated_port     = "22"
    }
  }
}
application_rule_collection {
    name     = "app_rule_collection1"
    priority = 600
    action   = "Allow"
    dynamic rule {
      for_each = var.firewall_application_rules
      content {
      name = "allow ${rule.key}"
      protocols {
        type = "Http"
        port = 80
      }
      protocols {
        type = "Https"
        port = 443
      }
      //to take private ip address of the VM from the map variable network_ip_addresses based on the rule key
      source_addresses  = [var.network_ip_addresses[rule.key].private_ip_address]
      destination_fqdns = [rule.value.allow_urls]
    }
  }

}
}
