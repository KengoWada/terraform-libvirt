variable "libvirt_networks" {
  type = map(object({
    name      = string
    autostart = optional(bool, true)
    mode      = optional(string, "nat")

    dns = optional(
      object({
        enable              = optional(string, "yes")
        forward_plain_names = optional(string, "yes")
      }),
      {}
    )

    domain = optional(
      object({
        name       = optional(string)
        local_only = optional(string, "yes")
      }),
      {}
    )

    ipv4 = object({
      address = string
      netmask = optional(string, "255.255.255.0")
    })

    dhcp_ranges = optional(
      list(object({
        start = string
        end   = string
      })),
      []
    )

    dhcp_hosts = optional(
      list(object({
        ip  = string
        mac = string
      })),
      []
    )
  }))
}
