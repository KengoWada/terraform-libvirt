variable "libvirt_cloudinit_volumes" {
  type = map(object({
    name = string
    pool = string
    path = string
  }))
}

variable "libvirt_base_volumes" {
  type = map(object({
    name = string
    pool = string
    path = string
  }))
}

variable "libvirt_vm_volumes" {
  type = map(object({
    name = string
    pool = string

    capacity   = number # 10 for 10Gib
    base_image = string
  }))
}
