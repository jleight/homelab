data "onepassword_vault" "this" {
  count = local.enabled ? 1 : 0

  name = var.vault
}
