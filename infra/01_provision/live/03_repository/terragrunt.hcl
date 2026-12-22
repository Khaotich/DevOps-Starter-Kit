terraform {
  source = "${get_repo_root()}//infra/01_provision/live/03_repository"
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

  harbor  = yamldecode(file("${local.repo_root}/config/services/harbor.yml"))
  forgejo = yamldecode(file("${local.repo_root}/config/services/forgejo.yml"))
  runner  = yamldecode(file("${local.repo_root}/config/services/runner.yml"))
}

inputs = {
  harbor_config  = merge(local.base_config, local.harbor)
  forgejo_config = merge(local.base_config, local.forgejo)
  runner_config  = merge(local.base_config, local.runner)
}
