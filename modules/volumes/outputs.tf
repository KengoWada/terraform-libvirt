output "vm_volume_paths" {
  value = {
    for key, vm_volume in libvirt_volume.vm_volumes :
    key => vm_volume.path
  }
}
