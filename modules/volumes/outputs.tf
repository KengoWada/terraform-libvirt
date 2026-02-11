output "vm_volume_paths" {
  value = {
    for key, vm_volume in libvirt_volume.vm_volumes :
    key => vm_volume.path
  }
}

output "cloudinit_volume_paths" {
  value = {
    for key, cloudinit_volume in libvirt_volume.cloudinit_volumes :
    key => cloudinit_volume.path
  }
}
