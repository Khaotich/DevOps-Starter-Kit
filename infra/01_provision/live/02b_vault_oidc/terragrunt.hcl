terraform {
  source = "${get_repo_root()}//infra/01_provision/live/02b_vault_oidc"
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

  vault = yamldecode(file("${local.repo_root}/config/services/vault.yml"))
  sso   = yamldecode(file("${local.repo_root}/config/services/sso.yml"))

  domain = local.base_config.dns_domain
  prefix = local.base_config.dns_prefix
}

inputs = {
  vault_url    = "https://${local.vault.hostname}.${local.domain}:${local.vault.vault_port}"
  root_ca_file = "${local.repo_root}/pki/root.crt"
  
  keycloak_url   = "https://${local.sso.keycloak_service_name}.${local.prefix}.${local.domain}"
  keycloak_realm = local.sso.keycloak_realm
  vault_public   = "https://${local.vault.vault_service_name}.${local.prefix}.${local.domain}"
  client_id      = local.vault.vault_client_id
}