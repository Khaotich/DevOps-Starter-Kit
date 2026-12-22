data "vault_kv_secret_v2" "forgejo" {
  mount = "secret"
  name  = "forgejo"
}

resource "keycloak_openid_client" "forgejo" {
  realm_id    = data.keycloak_realm.this.realm
  client_id   = var.forgejo_client_id
  name        = "Forgejo"
  description = "OIDC client for logging into Forgejo"
  enabled     = true

  access_type   = "CONFIDENTIAL"
  client_secret = data.vault_kv_secret_v2.forgejo.data["client_secret"]

  standard_flow_enabled        = true
  direct_access_grants_enabled = false

  root_url = var.forgejo_public_url
  base_url = "/"

  # Forgejo: /user/oauth2/<authentication source name>/callback
  valid_redirect_uris = ["${var.forgejo_public_url}/user/oauth2/${var.forgejo_oidc_source_name}/callback"]
  web_origins         = [var.forgejo_public_url]
}

resource "keycloak_group" "forgejo_admins" {
  realm_id = data.keycloak_realm.this.realm
  name     = var.forgejo_admin_group
}

resource "keycloak_openid_group_membership_protocol_mapper" "forgejo_groups" {
  realm_id  = data.keycloak_realm.this.realm
  client_id = keycloak_openid_client.forgejo.id
  name      = "groups"

  claim_name = "groups"
  full_path  = false
}
