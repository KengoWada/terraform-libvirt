resource "libvirt_pool" "pools" {
  for_each = var.libvirt_pools

  name = each.value.name
  type = "dir"

  target = {
    path = each.value.path

    permissions = {
      owner = each.value.owner
      group = each.value.owner_group
      mode  = each.value.mode
    }
  }
}
