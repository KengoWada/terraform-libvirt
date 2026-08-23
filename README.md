# Terraform Libvirt

This project provides Terraform configuration for managing libvirt resources.

The setup uses local state only and does not include a remote state backend. As a result, Terraform should be run from a single, consistent host where the state file is stored.

**Note**: This behavior is not mentioned in the official documentation, but in my environment remote `libvirt` connections over SSH required `?no_verify=1`. This may be environment-specific, but is documented here to avoid confusion later.

Example:
```text
qemu+ssh://user@host/system?no_verify=1
```

## Getting started locally

This project is designed to be bootstrapped with the repo's Makefile commands before you run Terraform directly.

1. Copy the example values and update the libvirt URI and pool paths for your local environment:

```bash
cp terraform.tfvars.tmpl terraform.tfvars
```

2. Initialize the working directory and create the local folders used by the project:

```bash
make init
```

This creates the `.ssh` and `images` folders and runs `terraform init`.

3. Generate a local SSH key for cloud-init and login usage:

```bash
make ssh-key ssh_key_comment="your-name@host" ssh_key_name="id_ed25519"
```

4. If the host server key is not already loaded into your SSH agent, add it before running Terraform:

```bash
ssh-add /path/to/.ssh/ssh-key-name
```

5. Download a base image if you need one for the VM templates:

```bash
make download-iso iso_name="debian_13.qcow2" iso_url="https://example.com/debian_13.qcow2"
```

6. After the values in `terraform.tfvars` match your libvirt host, continue with normal Terraform workflow:

```bash
terraform plan
terraform apply
```

The Makefile is intended to handle the setup steps that are repeated across local runs, while the actual VM lifecycle remains managed by Terraform commands.

## Provider - `dmacvicar/libvirt`

[Terraform Docs](https://registry.terraform.io/providers/dmacvicar/libvirt/latest/docs)

[Provider GitHub](https://github.com/dmacvicar/terraform-provider-libvirt) Leave a star 🌟

## Resources

### Pools

Storage pools are used to manage and organize disk resources in `libvirt`. This setup defines three separate pools: one for base backing images, one for cloud-init volumes, and one for virtual machine disks that are created using backing images.

**Note**: While undocumented, using numeric UID/GID values (as strings) for `owner` and `group` works in my setup. For example, `owner = "0"` and `group = "123"` behaves the same as `chown root:libvirt /path/to/pool`.

### Networks

Libvirt networks control VM connectivity and are intentionally kept simple in this setup. Networks can operate in `nat`, `route`, `bridge`, or `private` (isolated) modes. [libvirt docs](https://libvirt.org/formatnetwork.html#connectivity)

#### DNS, domain, and IPs

- DNS is optional per network
- Domains default to `<network>.homelab`
- One IPv4 subnet per network
- DHCP is only configured when ranges are provided

#### Design goal

This setup prioritizes clarity and predictability over advanced networking. The intent is to understand libvirt behavior and manage servers from a developer’s perspective, not to build production-grade networks.

### Cloudinit

Terraform creates the cloud-init disk on the machine running Terraform. To attach it to a remote libvirt VM, you must create a `libvirt_volume` based on that disk. Attach it to the VM to set hostname, users, SSH keys, etc. Use template variables for flexibility; cloud-init volumes must be raw, not QCOW2.


### Volumes

This module handles three types of volumes:

- **Cloud-init volumes** – raw disks generated locally by Terraform for VM initialization.
- **Base image volumes** – QCOW2 images downloaded or imported as a starting point for VMs.
- **VM volumes with backing stores** – QCOW2 disks based on a base image, supporting copy-on-write and snapshots.

All volumes are created via Terraform and can be attached to VMs.

### Domains

The Domains module defines virtual machines in libvirt. A domain represents a complete VM configuration including CPU, memory, disks, network interfaces, firmware, and optional guest agent integration.

This setup is designed specifically for cloud images, where initialization is handled exclusively through cloud-init. As a result, every VM requires a cloud-init disk.

#### VM Definition

Each VM (domain) is defined declaratively and may include:

- Memory allocation
- vCPU count
- Firmware configuration (BIOS or UEFI)
- Root disk (backed by a base image)
- cloud-init disk
- One or more network interfaces
- Optional QEMU guest agent support
- VMs are created from QCOW2 backing images to allow efficient cloning and snapshot support.
