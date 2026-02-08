variable "libvirt_cloudinit_disks" {
  type = map(object({
    name               = string
    template_file_path = string
    template_data      = optional(map(any), {})
  }))
}
