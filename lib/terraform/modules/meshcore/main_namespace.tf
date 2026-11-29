module "namespace" {
  source  = "../_registry/flux_managed_namespace"
  context = local.context

  vault = var.vault

  # The ImageBuild runs rootless BuildKit, which needs unconfined AppArmor and
  # seccomp and an unmasked /proc. Baseline forbids all three. The build pod
  # still runs in a user namespace, so it gets no real host root.
  pod_security_enforcement = "privileged"
}
