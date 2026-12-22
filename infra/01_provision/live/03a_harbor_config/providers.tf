provider "vault" {
  address      = var.vault_url
  ca_cert_file = var.root_ca_file
}

ephemeral "vault_kv_secret_v2" "harbor" {
  mount = "secret"
  name  = "harbor"
}

provider "harbor" {
  url      = var.harbor_url
  username = var.harbor_admin_user
  password = ephemeral.vault_kv_secret_v2.harbor.data["admin_password"]
}