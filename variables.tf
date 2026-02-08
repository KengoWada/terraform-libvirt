variable "libvirt_user" {
  type    = string
  default = null
}

variable "libvirt_host" {
  type    = string
  default = null
}

variable "libvirt_uri" {
  type    = string
  default = null

  validation {
    condition = (
      var.libvirt_uri != null ||
      (var.libvirt_user != null && var.libvirt_host != null)
    )
    error_message = "You must set either libvirt_uri or both libvirt_user and libvirt_host."
  }
}
