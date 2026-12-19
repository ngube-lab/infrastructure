variable "location" {
  type    = string
  default = "eastus"
}

variable "acr_name" {
  description = "Globally unique, 5-50 lowercase letters/digits, e.g. tapchecklabrn01"
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]{5,50}$", var.acr_name))
    error_message = "acr_name must be 5-50 lowercase letters or digits."
  }
}
