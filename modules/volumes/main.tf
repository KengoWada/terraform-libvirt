resource "libvirt_volume" "cloudinit_volumes" {
  for_each = var.libvirt_cloudinit_volumes

  name = each.value.name
  pool = each.value.pool

  create = {
    content = {
      url = each.value.path
    }
  }
}

resource "libvirt_volume" "base_volumes" {
  for_each = var.libvirt_base_volumes

  name = "${each.value.name}.qcow2"
  pool = each.value.pool

  target = { format = { type = "qcow2" } }

  create = {
    content = {
      url = each.value.path
    }
  }
}

resource "libvirt_volume" "vm_volumes" {
  for_each = var.libvirt_vm_volumes

  name     = each.value.name
  pool     = each.value.pool
  capacity = each.value.capacity * 1024 * 1024 * 1024

  target = { format = { type = "qcow2" } }

  backing_store = {
    format = { type = "qcow2" }
    path   = libvirt_volume.base_volumes[each.value.base_image].path
  }
}
