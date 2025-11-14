variable "resource_group_name" {
    type = string 
    description = "contains the name of resource group "
}
variable "location" {
    type = string 
    description = "contains the location of resource group "
}
variable "virtual_network_name" {
    type = string 
    description = "contains the name of virtual network "
}
variable "subnet_ids"{
    type = list(string)
    description = "contains the list of subnet ids in the virtual network"
}
variable "firewall_NAT_rules" {
  type = map(object(
    {
      destination_port_number = number
    }
  ))
}
variable "network_ip_addresses"{
    type = map(object(
        {
            private_ip_address = string
        }
    ))
}
variable "firewall_application_rules"{
  type = map(object(
    {
      allow_urls = string
    }
  ))
}
