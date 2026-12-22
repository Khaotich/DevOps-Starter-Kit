module "harbor" {
  source = "../../modules/vm"

  vm_config      = var.harbor_config
  proxmox_config = var.proxmox_config
  secrets_config = var.secrets_config
}

module "forgejo" {
  source = "../../modules/vm"

  vm_config      = var.forgejo_config
  proxmox_config = var.proxmox_config
  secrets_config = var.secrets_config
}

module "runner" {
  source = "../../modules/vm"

  vm_config      = var.runner_config
  proxmox_config = var.proxmox_config
  secrets_config = var.secrets_config
}
