resource "libvirt_network" "networks" {
  for_each = var.libvirt_networks

  name      = each.value.name
  autostart = each.value.autostart

  forward = each.value.mode != "private" ? { mode = each.value.mode } : null

  dns = {
    enable = each.value.dns.enable

    forward_plain_names = each.value.dns.forward_plain_names
  }

  domain = {
    name       = coalesce(each.value.domain.name, "${each.value.name}.homelab")
    local_only = each.value.domain.local_only
  }

  ips = [
    merge(
      {
        family  = "ipv4"
        address = each.value.ipv4.address
        netmask = each.value.ipv4.netmask
      },
      length(each.value.dhcp_ranges) > 0 ?
      {
        dhcp = {
          ranges = each.value.dhcp_ranges
          hosts  = each.value.dhcp_hosts
        }
      } :
      {}
    )
  ]
}
