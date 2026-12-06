variable "repo_root" {
  type = string
}

variable "dns_domain" {
  type = string
}

variable "vault_url" {
  type        = string
  description = "https://vault.<domain>:8200"
}

variable "root_ca_file" {
  type        = string
  description = "Path to the offline Root CA certificate (pki/root.crt)"
}

variable "ansible_creds_file" {
  type        = string
  description = "Where the AppRole credentials for Ansible are written (config/services/vault.yml)"
}

variable "agent_hosts" {
  type        = map(string)
  description = "Vault Agent host name => IP"
}

variable "intermediate_common_name" {
  type    = string
  default = "Lab Intermediate CA"
}

variable "intermediate_days" {
  type    = number
  default = 1825 # 5 years
}