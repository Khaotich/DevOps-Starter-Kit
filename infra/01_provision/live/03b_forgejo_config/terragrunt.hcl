terraform {
  source = "${get_repo_root()}//infra/01_provision/live/03b_forgejo_config"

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
  paths = ["../02a_vault_config", "../02d_keycloak_config", "../03a_harbor_config"]
}

locals {
  repo_root   = get_repo_root()
  base_config = yamldecode(file("${local.repo_root}/config/common.yml"))

  vault   = yamldecode(file("${local.repo_root}/config/services/vault.yml"))
  harbor  = yamldecode(file("${local.repo_root}/config/services/harbor.yml"))
  forgejo = yamldecode(file("${local.repo_root}/config/services/forgejo.yml"))
  runner  = yamldecode(file("${local.repo_root}/config/services/runner.yml"))
  sso     = yamldecode(file("${local.repo_root}/config/services/sso.yml"))

  domain = local.base_config.dns_domain
  prefix = local.base_config.dns_prefix
}

inputs = {
  vault_url    = "https://${local.vault.hostname}.${local.domain}:${local.vault.vault_port}"
  root_ca_file = "${local.repo_root}/pki/root.crt"

  forgejo_url        = "https://${local.forgejo.forgejo_service_name}.${local.prefix}.${local.domain}"
  forgejo_admin_user = local.forgejo.forgejo_admin_user

  forgejo_ssh_host = local.forgejo.ip
  ssh_user         = local.base_config.ssh_username
  ssh_key_file     = pathexpand(local.base_config.ssh_private_file_path)

  org_name         = local.forgejo.forgejo_org
  org_description  = local.forgejo.forgejo_org_description
  repositories     = local.forgejo.forgejo_repositories
  runner_name      = local.runner.forgejo_runner_name
  runner_scope     = local.runner.forgejo_runner_scope

  keycloak_url     = "https://${local.sso.keycloak_service_name}.${local.prefix}.${local.domain}"
  keycloak_realm   = local.sso.keycloak_realm
  oidc_client_id   = local.forgejo.forgejo_client_id
  oidc_source_name = local.forgejo.forgejo_oidc_source_name
  oidc_admin_group = local.forgejo.forgejo_oidc_admin_group
  harbor_registry  = "${local.harbor.harbor_service_name}.${local.prefix}.${local.domain}"
}
