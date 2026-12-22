terraform {
  source = "${get_repo_root()}//infra/01_provision/live/02a_vault_config"
}

include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependencies {
  paths = ["../02_core_services"]
}

locals {
  repo_root   = get_repo_root()
  base_config = yamldecode(file("${local.repo_root}/config/common.yml"))

  vault    = yamldecode(file("${local.repo_root}/config/services/vault.yml"))
  haproxy  = yamldecode(file("${local.repo_root}/config/services/haproxy.yml"))
  postgres = yamldecode(file("${local.repo_root}/config/services/postgresql.yml"))
  sso      = yamldecode(file("${local.repo_root}/config/services/sso.yml"))
  harbor   = yamldecode(file("${local.repo_root}/config/services/harbor.yml"))
  forgejo  = yamldecode(file("${local.repo_root}/config/services/forgejo.yml"))
}

inputs = {
  repo_root  = local.repo_root
  dns_domain = local.base_config.dns_domain

  vault_url    = "https://${local.vault.hostname}.${local.base_config.dns_domain}:${local.vault.vault_port}"
  root_ca_file = "${local.repo_root}/pki/root.crt"

  ansible_creds_file = local.vault.vault_approle_ansible_creds_file

  agent_hosts = {
    vault      = local.vault.ip
    haproxy    = local.haproxy.ip
    postgresql = local.postgres.ip
    keycloak   = local.sso.ip
    harbor     = local.harbor.ip
    forgejo    = local.forgejo.ip
  }
}