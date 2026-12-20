variable "subscription_id" {
  type = string
}

variable "location" {
  type    = string
  default = "swedencentral"
}

variable "github_oidc_subject_prefix" {
  type    = string
  default = "repo:nyckosleducmanage@104419256/FoundryAgentForAKS@1504551354"
}
