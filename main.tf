module "pools" {
  source = "./modules/pools"

  libvirt_pools = var.volume_pools
}

module "networks" {
  source = "./modules/networks"

  # libvirt_networks = var.networks
  libvirt_networks = {
    for key, net in var.networks :
    key => merge(
      net,
      {
        dhcp_hosts = local.dhcp_hosts_by_network[key]
      }
    )
  }
}

module "cloudinit" {
  source = "./modules/cloudinit"

  libvirt_cloudinit_disks = local.cloudinit_disks
}

module "volumes" {
  source = "./modules/volumes"

  libvirt_cloudinit_volumes = local.cloudinit_volumes

  libvirt_base_volumes = local.base_images

  libvirt_vm_volumes = local.vm_volumes
}

module "vm" {
  source = "./modules/domains"

  for_each = local.vms

  name    = each.value.name
  memory  = each.value.memory
  vcpu    = each.value.vcpu
  running = each.value.running
  os      = each.value.os

  root_disk       = each.value.root_disk
  cloud_init_disk = each.value.cloud_init_disk
  interfaces      = each.value.interfaces
}
