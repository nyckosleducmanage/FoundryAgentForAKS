variable "project_endpoint" {
  type = string
}

variable "image" {
  type = string

  validation {
    condition     = can(regex("@sha256:[0-9a-f]{64}$", var.image))
    error_message = "The image must be referenced by its sha256 digest."
  }
}

variable "model_deployment_name" {
  type = string
}

variable "agents" {
  type = map(string)
}

variable "rai_policy_id" {
  type = string

  validation {
    condition     = can(regex("^/subscriptions/[^/]+/resourceGroups/[^/]+/.+/raiPolicies/[^/]+$", var.rai_policy_id))
    error_message = "rai_policy_id must be the full ARM ID of a RAI policy."
  }
}
