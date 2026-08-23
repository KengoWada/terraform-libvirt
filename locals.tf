locals {
  dhcp_hosts_by_network = {
    for net_name in keys(var.networks) :
    net_name => flatten([
      for vm_name, vm in var.nodes :
      [
        for network in vm.networks :
        {
          mac = network.macaddress
          ip  = network.ip
        }
        if network.name == net_name && network.mode == "nat" && network.name != "default" && network.macaddress != null && network.ip != null
      ]
    ])
  }

  base_images = {
    for key, base_image in var.base_images :
    key => {
      name = base_image.name
      pool = module.pools.libvirt_pools["base_images"].name
      path = base_image.image_path
    }
  }

  cloudinit_disks = {
    for key, node in var.nodes :
    key => {
      name               = key
      template_file_path = node.cloudinit.template_file_path
      template_data = merge(
        node.cloudinit.template_data,
        { domain = module.networks.network_names[node.primary_network].domain }
      )
    }
    if node.cloudinit != null
  }

  cloudinit_volumes = {
    for key, cloudinit_disk in local.cloudinit_disks :
    key => {
      name = "${cloudinit_disk.name}_cloudinit"
      pool = module.pools.libvirt_pools["cloudinit"].name
      path = module.cloudinit.cloudinit_disk_paths[key].path
    }
  }

  vm_volumes = {
    for key, node in var.nodes :
    key => {
      name       = node.name
      pool       = module.pools.libvirt_pools["vm_volumes"].name
      capacity   = node.vm_volume.capacity
      base_image = node.vm_volume.base_image
    }
  }

  vms = {
    for key, node in var.nodes :
    key => {
      name    = node.name
      memory  = node.memory
      vcpu    = node.vcpu
      running = node.running
      os      = node.os

      root_disk = {
        path = module.volumes.vm_volume_paths[key]
      }

      cloud_init_disk = try(
        {
          path = module.volumes.cloudinit_volume_paths[key]
        },
        null
      )

      interfaces = [
        for network in node.networks :
        {
          mode         = network.mode
          network_name = network.mode == "nat" && network.name != "default" ? module.networks.network_names[network.name].name : network.name
          macaddress   = network.macaddress
        }
      ]
    }
  }
}
