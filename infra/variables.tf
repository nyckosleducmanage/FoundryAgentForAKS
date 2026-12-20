variable "subscription_id" {
  type = string
}

variable "location" {
  type    = string
  default = "swedencentral"
}

variable "name" {
  type    = string
  default = "faaks"
}

variable "kubernetes_version" {
  type    = string
  default = "1.36.3"
}

variable "system_vm_size" {
  type    = string
  default = "Standard_D2ads_v6"
}

variable "sandbox_vm_size" {
  type    = string
  default = "Standard_D4ads_v6"
}

variable "model" {
  type = object({
    name     = string
    version  = string
    sku      = string
    capacity = number
  })
  default = {
    name     = "gpt-5.4-mini"
    version  = "2026-03-17"
    sku      = "GlobalStandard"
    capacity = 50
  }
}

variable "readers" {
  type    = list(string)
  default = []
}
