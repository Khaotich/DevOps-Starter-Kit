provider "vault" {
  address      = var.vault_url
  ca_cert_file = var.root_ca_file
}

ephemeral "vault_kv_secret_v2" "forgejo" {
  mount = "secret"
  name  = "forgejo"
}

provider "forgejo" {
  host     = var.forgejo_url
  username = var.forgejo_admin_user
  password = ephemeral.vault_kv_secret_v2.forgejo.data["admin_password"]
}
