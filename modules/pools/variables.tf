variable "libvirt_pools" {
  description = "Libvirt storage pools configuration"

  type = map(object({
    name        = string
    path        = string
    owner       = string
    owner_group = string
    mode        = string
  }))
}
