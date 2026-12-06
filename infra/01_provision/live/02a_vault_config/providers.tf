provider "vault" {
  address      = var.vault_url
  ca_cert_file = var.root_ca_file
}
