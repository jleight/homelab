variable "vault" {
  description = "The name of the 1Password vault containing Terraform secrets."
  type        = string
  default     = "Terraform"
}

variable "matrix_internal_base_url" {
  description = "The homeserver's in-cluster client-server API base URL, for Alertmanager to post to."
  type        = string
}
