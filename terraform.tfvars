resource_group_name = "app-grp"
location = "UK South"



network_security_group_rules = [ 
    {
        priority = 300
        destination_port_range = "22"
  
},
{
        priority = 310
        destination_port_range = "80"
}
 ]

environment = {
  "app01-network" = {
      virtual_network_address_space="10.0.0.0/16"
      subnets={
        //name of subnets web and app
        web={
            subnet_address_prefix="10.0.0.0/24"
            network_interfaces=[
              {
              name="web-interface-01"
              virtual_machine_name="webvm01"
              script_name="install_web.sh"
              }
              ]
            }        
        app={
            subnet_address_prefix="10.0.1.0/24"
            network_interfaces=[{
              name="app-interface-01"
              virtual_machine_name="appvm01"
              script_name="install_web.sh"
              }]    
            }
            }
            
        }}
      
    

 
storage_account_details = {
  account_prefix = "appstore"
  account_tier = "Standard"
  account_replication_key = "LRS"
  account_kind = "StorageV2"
}

container_names = ["scripts","data"]

blobs = {
  "install_web.sh" = {
     container_name = "scripts"
        blob_location = "./modules/Compute/VirtualMachines/install_web.sh"

  }
  
}

firewall_NAT_rules = {
  "webinterface01" = {
      destination_port_number = 4001
  }
  "appinterface01" = {
      destination_port_number = 4002
  }
}

firewall_application_rules = {
  "webinterface01" = {
    allow_urls = "www.microsoft.com"
  }
  "appinterface01" = {
    allow_urls = "www.github.com"
  }
}