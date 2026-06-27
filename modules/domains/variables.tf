variable "name" {
  type = string
}

variable "memory" {
  type = object({
    capacity = number
    unit     = optional(string, "MiB")
  })
}

variable "vcpu" {
  type = number
}

variable "running" {
  type    = bool
  default = true
}

variable "type" {
  type    = string
  default = "kvm"
}

variable "os" {
  type = object({
    type         = optional(string, "hvm")
    type_arch    = optional(string, "x86_64")
    type_machine = optional(string, "q35")

    firmware     = optional(string, null)
    loader       = optional(string, null)
    loader_type  = optional(string, null)
    boot_devices = optional(list(map(any)), [{ dev = "hd" }])

    nv_ram_template = optional(string, "/usr/share/OVMF/OVMF_VARS_4M.fd") # This assumes a Debian host
    nv_ram_dest     = optional(string, "/var/lib/libvirt/qemu/nvram/uefi-vm.fd")
  })
}

variable "root_disk" {
  type = object({
    path = string
    bus  = optional(string, "virtio")
    dev  = optional(string, "vda")
  })
}

variable "cloud_init_disk" {
  type = object({
    path = string
    bus  = optional(string, "sata")
    dev  = optional(string, "sda")
  })

  default = null
}

variable "interfaces" {
  description = "Network interfaces for the VM"
  type = list(object({
    mode         = string # nat(For any libvirt managed network) | bridge
    macaddress   = optional(string)
    network_name = optional(string) # Name of the network
  }))

  validation {
    condition = alltrue([
      for interface in var.interfaces :
      contains(["nat", "bridge"], interface.mode)
    ])
    error_message = "Interface mode must be nat or bridge"
  }
}
