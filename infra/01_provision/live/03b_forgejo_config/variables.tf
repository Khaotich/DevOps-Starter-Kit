variable "vault_url" {
  type        = string
  description = "https://vault.<domain>:8200"
}

variable "root_ca_file" {
  type        = string
  description = "Path to the lab Root CA certificate (pki/root.crt)"
}

variable "forgejo_url" {
  type        = string
  description = "Public Forgejo URL (through HAProxy), e.g. https://forgejo.sys.internal"
}

variable "forgejo_admin_user" {
  type        = string
  description = "Bootstrap administrator created by Ansible (password: secret/forgejo admin_password)"
}

variable "forgejo_ssh_host" {
  type        = string
  description = "IP of the Forgejo VM (SSH, used only for runner registration)"
}

variable "ssh_user" {
  type = string
}

variable "ssh_key_file" {
  type = string
}

variable "org_name" {
  type = string
}

variable "org_description" {
  type    = string
  default = ""
}

variable "repositories" {
  type = map(object({
    description = optional(string, "")
  }))
  description = "Repositories created (empty, private) in the organization. Key = repository name."
}

variable "runner_scope" {
  type        = string
  default     = ""
  description = "Runner scope: empty = instance-wide, an organization name = that organization only"
}

variable "keycloak_url" {
  type = string
}

variable "keycloak_realm" {
  type = string
}

variable "oidc_client_id" {
  type = string
}

variable "oidc_source_name" {
  type = string
}

variable "oidc_admin_group" {
  type = string
}

variable "runner_name" {
  type        = string
  description = "Name under which the runner is registered"
}

variable "harbor_registry" {
  type        = string
  description = "Harbor host name handed to CI as the HARBOR_REGISTRY variable"
}
