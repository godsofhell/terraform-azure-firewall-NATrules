output "subnet_ids"{
    value = values(azurerm_subnet.network_subnets)[*].id
}
output "private_ip_addresses"{
    value ={
        // Create a map of network interface names to their private IP addresses
        for interface in azurerm_network_interface.network_interfaces :
        interface.name => ({
            private_ip_addresses = interface.private_ip_addresses
        })
    }
}