# variable "name" {
#   type        = string
#   description = "Network name"
# }

# variable "autostart" {
#   type        = bool
#   default     = true
#   description = "Autostart the network"
# }

# variable "forward_mode" {
#   type        = string
#   default     = "nat"
#   description = "Type of network to create, NAT, routed or none for internal network"
# }

# variable "dns" {
#   type = object({
#     enable = optional(string, "yes")

#     forward_plain_names = optional(string, "yes")
#   })
#   default = {}
# }

# variable "domain" {
#   type = object({
#     name       = optional(string)
#     local_only = optional(string, "yes")
#   })
#   default = {}
# }

# variable "ipv4" {
#   type = object({
#     address = string
#     netmask = optional(string, "255.255.255.0")
#   })
# }

# variable "dhcp_ranges" {
#   type = list(object({
#     start = string
#     end   = string
#   }))
#   default = []
# }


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
  }))
}
