output "network_names" {
  value = {
    for key, network in libvirt_network.networks :
    key => {
      name   = network.name
      domain = network.domain.name
    }
  }
}
