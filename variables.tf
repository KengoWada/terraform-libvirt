variable "libvirt_user" {
  type    = string
  default = null
}

variable "libvirt_host" {
  type    = string
  default = null
}

variable "libvirt_uri" {
  type    = string
  default = null

  validation {
    condition = (
      var.libvirt_uri != null ||
      (var.libvirt_user != null && var.libvirt_host != null)
    )
    error_message = "You must set either libvirt_uri or both libvirt_user and libvirt_host."
  }
}

variable "volume_pools" {
  type = map(object({
    name        = string
    path        = string
    mode        = string
    owner       = string
    owner_group = string
  }))

  validation {
    condition = alltrue([
      for pool_name in ["base_images", "vm_volumes", "cloudinit"] :
      contains(keys(var.volume_pools), pool_name)
    ])
    error_message = "volume_pools must include base_images, vm_volumes, and cloudinit entries."
  }
}

variable "networks" {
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

  validation {
    condition = alltrue([
      for _, network in var.networks :
      contains(["nat", "route", "bridge", "private"], network.mode)
    ])
    error_message = "Network mode must be one of nat, route, bridge, or private."
  }
}


variable "base_images" {
  type = map(object({
    name       = string
    image_path = string
  }))
}


variable "nodes" {
  type = map(object({
    name = string
    memory = object({
      capacity = number
      unit     = optional(string, "MiB")
    })
    vcpu    = optional(number, 1)
    running = optional(bool, true)

    os = object({
      type         = optional(string, "hvm")
      type_arch    = optional(string, "x86_64")
      type_machine = optional(string, "q35")

      firmware     = optional(string, null)
      loader       = optional(string, null)
      loader_type  = optional(string, null)
      boot_devices = optional(list(map(any)), [{ dev = "hd" }])
    })

    cloudinit = optional(object({
      template_file_path = string
      template_data      = map(any)
    }), null)

    vm_volume = object({
      capacity   = number
      base_image = string
    })

    primary_network = string
    networks = list(object({
      name       = string
      mode       = optional(string, "nat")
      ip         = optional(string) # For static IP
      macaddress = optional(string)
    }))
  }))

  validation {
    condition = alltrue([
      for _, node in var.nodes :
      contains(keys(var.base_images), node.vm_volume.base_image)
    ])
    error_message = "Each node vm_volume.base_image must reference a key in base_images."
  }

  validation {
    condition = alltrue([
      for _, node in var.nodes :
      contains(keys(var.networks), node.primary_network)
    ])
    error_message = "Each node primary_network must reference a key in networks."
  }

  validation {
    condition = alltrue(flatten([
      for _, node in var.nodes : [
        for network in node.networks :
        network.name == "default" || contains(keys(var.networks), network.name)
      ]
    ]))
    error_message = "Each node network must be default or reference a key in networks."
  }

  validation {
    condition = alltrue(flatten([
      for _, node in var.nodes : [
        for network in node.networks :
        (network.ip == null && network.macaddress == null) || (network.ip != null && network.macaddress != null)
      ]
    ]))
    error_message = "Static network reservations must set both ip and macaddress."
  }
}
