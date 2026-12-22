terraform {
  source = "${get_repo_root()}//infra/01_provision/live/02d_keycloak_config"
}

include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependencies {
  paths = ["../02a_vault_config"]
}

locals {
  repo_root   = get_repo_root()
  base_config = yamldecode(file("${local.repo_root}/config/common.yml"))

  vault  = yamldecode(file("${local.repo_root}/config/services/vault.yml"))
  sso    = yamldecode(file("${local.repo_root}/config/services/sso.yml"))
  harbor = yamldecode(file("${local.repo_root}/config/services/harbor.yml"))
  forgejo = yamldecode(file("${local.repo_root}/config/services/forgejo.yml"))

  domain = local.base_config.dns_domain
  prefix = local.base_config.dns_prefix
}

inputs = {
  vault_url    = "https://${local.vault.hostname}.${local.domain}:${local.vault.vault_port}"
  root_ca_file = "${local.repo_root}/pki/root.crt"

  keycloak_url        = "https://${local.sso.keycloak_service_name}.${local.prefix}.${local.domain}"
  keycloak_realm      = local.sso.keycloak_realm
  keycloak_admin_user = local.sso.keycloak_admin_user

  vault_public_url = "https://${local.vault.vault_service_name}.${local.prefix}.${local.domain}"
  vault_client_id  = local.vault.vault_client_id

  harbor_public_url  = "https://${local.harbor.harbor_service_name}.${local.prefix}.${local.domain}"
  harbor_client_id   = local.harbor.harbor_client_id
  harbor_admin_group = local.harbor.harbor_oidc_admin_group
  harbor_admins      = local.harbor.harbor_admins

  forgejo_public_url       = "https://${local.forgejo.forgejo_service_name}.${local.prefix}.${local.domain}"
  forgejo_client_id        = local.forgejo.forgejo_client_id
  forgejo_oidc_source_name = local.forgejo.forgejo_oidc_source_name
  forgejo_admin_group      = local.forgejo.forgejo_oidc_admin_group
}