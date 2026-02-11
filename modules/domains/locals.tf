locals {
  interface_modes = [for interface in var.interfaces : interface.mode]

  nat_count    = length([for m in local.interface_modes : m if m == "nat"])
  bridge_count = length([for m in local.interface_modes : m if m == "bridge"])
  total_count  = length(local.interface_modes)

  interface_source = (
    local.nat_count == local.total_count ? "lease" :
    local.bridge_count == local.total_count ? "agent" :
    "any"
  )

  libvirt_interfaces = [
    for interface in var.interfaces : merge(
      {
        model = {
          type = "virtio"
        }

        wait_for_ip = {
          timeout = 300
          source  = interface.mode == "nat" ? "lease" : "agent"
        }
      },

      interface.macaddress != null ? {
        mac = {
          address = interface.macaddress
          check   = "yes"
          type    = "static"
        }
      } : {},

      interface.mode == "nat" ? {
        source = {
          network = {
            network = coalesce(interface.network_name, "default")
          }
        }
        } : {
        source = {
          bridge = {
            bridge = coalesce(interface.network_name, "br0")
          }
        }
      }
    )
  ]
}
