data "http" "harbor_ready" {
  url         = "${var.harbor_url}/api/v2.0/health"
  ca_cert_pem = file(var.root_ca_file)

  retry {
    attempts     = 30
    min_delay_ms = 10000
    max_delay_ms = 10000
  }

  lifecycle {
    postcondition {
      condition     = self.status_code == 200
      error_message = "Harbor did not return HTTP 200 for /api/v2.0/health."
    }
  }
}

data "vault_kv_secret_v2" "harbor" {
  mount = "secret"
  name  = "harbor"
}

resource "harbor_config_auth" "oidc" {
  auth_mode = "oidc_auth"

  oidc_name          = "keycloak"
  oidc_endpoint      = "${var.keycloak_url}/realms/${var.keycloak_realm}"
  oidc_client_id     = var.oidc_client_id
  oidc_client_secret = data.vault_kv_secret_v2.harbor.data["client_secret"]
  oidc_scope         = "openid,profile,email,offline_access"
  oidc_user_claim    = "preferred_username"
  oidc_groups_claim  = "groups"
  oidc_admin_group   = var.oidc_admin_group
  oidc_auto_onboard  = true
  oidc_verify_cert   = var.oidc_verify_cert

  depends_on = [data.http.harbor_ready]
}

resource "harbor_config_system" "this" {
  project_creation_restriction = "adminonly"

  depends_on = [data.http.harbor_ready]
}

resource "harbor_registry" "upstream" {
  for_each = var.proxy_registries

  name          = each.key
  provider_name = each.value.provider
  endpoint_url  = each.value.endpoint

  depends_on = [data.http.harbor_ready]
}

resource "harbor_project" "proxy" {
  for_each = var.proxy_registries

  name                   = each.key
  registry_id            = harbor_registry.upstream[each.key].registry_id
  public                 = var.proxy_projects_public
  vulnerability_scanning = var.trivy_enabled
  force_destroy          = true
}

resource "harbor_project" "infra" {
  name                   = "infra"
  public                 = false
  vulnerability_scanning = var.trivy_enabled
  force_destroy          = true
}

resource "harbor_robot_account" "ci" {
  name        = "ci"
  description = "CI (Forgejo runner): pull and push images in the infra project"
  level       = "project"

  permissions {
    kind      = "project"
    namespace = harbor_project.infra.name

    access {
      action   = "pull"
      resource = "repository"
    }
    access {
      action   = "push"
      resource = "repository"
    }
  }
}

resource "vault_kv_secret_v2" "harbor_ci" {
  mount = "secret"
  name  = "harbor-ci"

  data_json = jsonencode({
    username = harbor_robot_account.ci.full_name
    password = harbor_robot_account.ci.secret
  })
}

resource "harbor_garbage_collection" "weekly" {
  schedule        = "Weekly"
  delete_untagged = true

  depends_on = [data.http.harbor_ready]
}
