output "libvirt_pools" {
  description = "Libvirt pools"

  value = {
    for key, pool in libvirt_pool.pools :
    key => {
      name = pool.name
      path = pool.target.path
    }
  }
}
