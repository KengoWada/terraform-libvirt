# module "pools" {
#   source = "./modules/pools"

#   libvirt_pools = {
#     base_images = {
#       name        = "base_images"
#       path        = "~/qemu/terraform/base_images"
#       mode        = "0755"
#       owner       = "0"
#       owner_group = "105"
#     }
#     vm_volumes = {
#       name        = "vm_volumes"
#       path        = "~/qemu/terraform/vm_volumes"
#       mode        = "0755"
#       owner       = "0"
#       owner_group = "105"
#     }
#     cloudinit = {
#       name        = "cloudinit"
#       path        = "~/qemu/terraform/cloudinit"
#       mode        = "0755"
#       owner       = "0"
#       owner_group = "105"
#     }
#   }
# }

# module "networks" {
#   source = "./modules/networks"

#   libvirt_networks = {
#     test_nat = {
#       name = "test_nat"
#       ipv4 = {
#         address = "10.10.10.0"
#       }
#     }

#     test_routed = {
#       name = "test_routed"
#       mode = "route"
#       ipv4 = {
#         address = "10.10.11.0"
#       }
#     }

#     test_private = {
#       name      = "test_private"
#       autostart = false
#       mode      = "private"

#       ipv4 = {
#         address = "10.10.12.0"
#       }

#       dhcp_ranges = [{ start : "10.10.12.125", end : "10.10.12.254" }]
#     }
#   }
# }

# module "cloudinit" {
#   source = "./modules/cloudinit"

#   libvirt_cloudinit_disks = {
#     debian13 = {
#       name               = "debian13"
#       template_file_path = "./cloudinit/debian13.yaml.tmpl"
#       template_data = {
#         hostname     = "debian"
#         username     = "ansible"
#         user_ssh_key = "somekey"
#       }
#     }
#   }
# }

# module "volumes" {
#   source = "./modules/volumes"

#   libvirt_cloudinit_volumes = {
#     debian = {
#       name = "debian_cloudinit"
#       pool = "default"
#       path = module.cloudinit.cloudinit_disk_paths["debian13"].path
#     }
#   }

#   libvirt_base_volumes = {
#     debian13 = {
#       name = "debian_base"
#       pool = "default"
#       path = "./images/debian_13.qcow2"
#     }
#   }

#   libvirt_vm_volumes = {
#     postgres = {
#       name = "debian_base"
#       pool = "default"

#       capacity   = 20
#       base_image = "debian13"
#     }
#   }
# }
