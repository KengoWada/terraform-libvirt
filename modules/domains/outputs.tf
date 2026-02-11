data "libvirt_domain_interface_addresses" "all" {
  domain = libvirt_domain.vm.name
  source = local.interface_source

  depends_on = [libvirt_domain.vm]
}

output "interfaces" {
  value = {
    for interface in data.libvirt_domain_interface_addresses.all.interfaces :
    interface.hwaddr => one([
      for addr in interface.addrs :
      addr.addr if addr.type == "ipv4"
    ])
  }
}
