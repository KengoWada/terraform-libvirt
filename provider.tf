locals {
  effective_libvirt_uri = (
    var.libvirt_uri != null
    ? var.libvirt_uri
    : "qemu+ssh://${var.libvirt_user}@${var.libvirt_host}/system"
  )
}

provider "libvirt" {
  uri = local.effective_libvirt_uri
}
