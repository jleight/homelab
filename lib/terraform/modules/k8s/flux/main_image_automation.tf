# Updates the images used by more than one namespace, whose ImagePolicies live
# in lib/flux/apps/flux-system/images. An automation only applies policies from
# its own namespace, so the per-namespace ones in flux_managed_namespace leave
# these alone, and each bump lands as a single commit.
resource "kubectl_manifest" "shared_image_automation" {
  count = local.push_enabled ? 1 : 0

  server_side_apply = true

  yaml_body = yamlencode({
    apiVersion = "image.toolkit.fluxcd.io/v1"
    kind       = "ImageUpdateAutomation"

    metadata = {
      namespace = local.namespace
      name      = "shared-images"
    }

    spec = {
      interval = "30m"

      sourceRef = {
        kind      = "GitRepository"
        namespace = module.git_repository.namespace
        name      = module.git_repository.name
      }

      git = {
        checkout = {
          ref = {
            branch = module.git_repository.branch
          }
        }

        commit = {
          author = {
            name  = "flux"
            email = "flux@leightha.us"
          }

          messageTemplate = chomp(<<-EOT
            Update shared container images

            {{ range .Changed.Changes -}}
            - {{ .OldValue }} -> {{ .NewValue }}
            {{ end -}}
          EOT
          )
        }

        push = {
          branch = module.git_repository.branch
        }
      }

      update = {
        strategy = "Setters"
        path     = "./lib/flux/apps"
      }
    }
  })
}
