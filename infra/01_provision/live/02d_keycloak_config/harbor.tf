data "vault_kv_secret_v2" "harbor" {
  mount = "secret"
  name  = "harbor"
}

resource "keycloak_openid_client" "harbor" {
  realm_id    = data.keycloak_realm.this.realm
  client_id   = var.harbor_client_id
  name        = "Harbor"
  description = "OIDC client for logging into the Harbor registry"
  enabled     = true

  access_type   = "CONFIDENTIAL"
  client_secret = data.vault_kv_secret_v2.harbor.data["client_secret"]

  standard_flow_enabled        = true
  direct_access_grants_enabled = false

  root_url = var.harbor_public_url
  base_url = "/"

  valid_redirect_uris = ["${var.harbor_public_url}/c/oidc/callback"]
  web_origins         = [var.harbor_public_url]
}

resource "keycloak_group" "harbor_admins" {
  realm_id = data.keycloak_realm.this.realm
  name     = var.harbor_admin_group
}

resource "keycloak_openid_group_membership_protocol_mapper" "harbor_groups" {
  realm_id  = data.keycloak_realm.this.realm
  client_id = keycloak_openid_client.harbor.id
  name      = "groups"

  claim_name = "groups"
  full_path  = false
}

data "keycloak_user" "harbor_admin" {
  for_each = toset(var.harbor_admins)

  realm_id = data.keycloak_realm.this.realm
  username = each.key
}

resource "keycloak_user_groups" "harbor_admin" {
  for_each = data.keycloak_user.harbor_admin

  realm_id   = data.keycloak_realm.this.realm
  user_id    = each.value.id
  group_ids  = [keycloak_group.harbor_admins.id]
  exhaustive = false
}