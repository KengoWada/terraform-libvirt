resource "libvirt_domain" "vm" {
  name = var.name

  vcpu    = var.vcpu
  type    = var.type
  running = var.running

  memory      = var.memory.capacity
  memory_unit = var.memory.unit

  features = {
    acpi = var.os.firmware == "efi"
  }

  cpu = {
    mode = "host-passthrough"
  }

  os = {
    type         = var.os.type
    type_arch    = var.os.type_arch
    type_machine = var.os.type_machine

    firmware     = var.os.firmware
    loader       = var.os.loader
    loader_type  = var.os.loader_type
    boot_devices = var.os.boot_devices

    nv_ram = {
      nv_ram   = var.os.nv_ram_dest
      template = var.os.nv_ram_template
    }
  }


  devices = {
    disks = concat(
      [
        {
          source = {
            file = {
              file = var.root_disk.path
            }
          }

          driver = {
            name    = "qemu"
            type    = "qcow2"
            discard = "unmap"
          }

          target = {
            dev = var.root_disk.dev
            bus = var.root_disk.bus
          }
        }
      ],
      var.cloud_init_disk != null ? [
        {
          source = {
            file = {
              file = var.cloud_init_disk.path
            }
          }

          device = "cdrom"

          driver = {
            name = "qemu"
            type = "raw"
          }

          target = {
            dev = var.cloud_init_disk.dev
            bus = var.cloud_init_disk.bus
          }
        }
      ] : []
    )

    interfaces = local.libvirt_interfaces

    consoles = [{
      type = "pty"
      target = {
        type = "serial"
      }
    }]

    channels = [
      {
        source = { unix = {} }
        target = {
          virt_io = {
            name = "org.qemu.guest_agent.0"
          }
        }
      },
    ]
  }
}
