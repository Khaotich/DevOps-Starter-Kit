terraform {
  source = "${get_repo_root()}//infra/01_provision/live/03a_harbor_config"

  extra_arguments "lab_ca" {
    commands = ["validate", "plan", "apply", "destroy", "refresh", "import"]
    env_vars = {
      SSL_CERT_FILE = "${get_repo_root()}/pki/root.crt"
    }
  }
}

include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependencies {
  paths = ["../02a_vault_config", "../02d_keycloak_config"]
}

locals {
  repo_root   = get_repo_root()
  base_config = yamldecode(file("${local.repo_root}/config/common.yml"))

  vault  = yamldecode(file("${local.repo_root}/config/services/vault.yml"))
  sso    = yamldecode(file("${local.repo_root}/config/services/sso.yml"))
  harbor = yamldecode(file("${local.repo_root}/config/services/harbor.yml"))

  domain = local.base_config.dns_domain
  prefix = local.base_config.dns_prefix
}

inputs = {
  vault_url    = "https://${local.vault.hostname}.${local.domain}:${local.vault.vault_port}"
  root_ca_file = "${local.repo_root}/pki/root.crt"

  harbor_url        = "https://${local.harbor.harbor_service_name}.${local.prefix}.${local.domain}"
  harbor_admin_user = local.harbor.harbor_admin_user
  trivy_enabled     = local.harbor.harbor_trivy_enabled

  keycloak_url      = "https://${local.sso.keycloak_service_name}.${local.prefix}.${local.domain}"
  keycloak_realm    = local.sso.keycloak_realm
  oidc_client_id    = local.harbor.harbor_client_id
  oidc_admin_group  = local.harbor.harbor_oidc_admin_group

  proxy_registries = local.harbor.harbor_proxy_registries
}