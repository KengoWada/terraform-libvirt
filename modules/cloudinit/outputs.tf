output "cloudinit_disk_paths" {
  value = {
    for key, cloudinit_disk in libvirt_cloudinit_disk.cloudinit_disks :
    key => {
      path = cloudinit_disk.path
    }
  }
}
