resource "libvirt_cloudinit_disk" "cloudinit_disks" {
  for_each = var.libvirt_cloudinit_disks

  name = each.value.name

  meta_data = yamlencode({})

  user_data = templatefile(
    each.value.template_file_path,
    each.value.template_data
  )
}
