terraform {
  source = "${get_repo_root()}//infra/01_provision/live/01a_dns"
}

include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependencies {
  paths = ["../01_network"]
}

locals {
  repo_root   = get_repo_root()
  base_config = yamldecode(file("${local.repo_root}/config/common.yml"))

  dns      = yamldecode(file("${local.repo_root}/config/services/dns.yml"))
  haproxy  = yamldecode(file("${local.repo_root}/config/services/haproxy.yml"))
  postgres = yamldecode(file("${local.repo_root}/config/services/postgresql.yml"))
  vault    = yamldecode(file("${local.repo_root}/config/services/vault.yml"))
  sso      = yamldecode(file("${local.repo_root}/config/services/sso.yml"))
  harbor   = yamldecode(file("${local.repo_root}/config/services/harbor.yml"))
  forgejo  = yamldecode(file("${local.repo_root}/config/services/forgejo.yml"))
  runner   = yamldecode(file("${local.repo_root}/config/services/runner.yml"))
}

inputs = {
  dns_server = local.dns.ip
  dns_domain = local.base_config.dns_domain
  dns_prefix = local.base_config.dns_prefix
  network    = local.base_config.network
  cidr       = local.base_config.cidr

  # hostname => IP; the single source of truth is config/services/*.yml
  hosts = {
    (local.postgres.hostname) = local.postgres.ip
    (local.vault.hostname)    = local.vault.ip
    (local.sso.hostname)      = local.sso.ip
    (local.haproxy.hostname)  = local.haproxy.ip
    (local.harbor.hostname)   = local.harbor.ip
    (local.forgejo.hostname)  = local.forgejo.ip
    (local.runner.hostname)   = local.runner.ip
  }

  # *.<dns_prefix>.<dns_domain> -> HAProxy (edge)
  edge_ip = local.haproxy.ip
}