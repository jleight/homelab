resource "random_pet" "postgres_user" {
  count = local.enabled ? 1 : 0
}

resource "random_password" "postgres_user" {
  count = local.enabled ? 1 : 0

  length  = 64
  special = false
}

resource "kubernetes_secret_v1" "postgres" {
  count = local.enabled ? 1 : 0

  metadata {
    namespace = local.namespace
    name      = "${local.name}-postgres"
  }

  data = {
    username = local.postgres_username
    password = local.postgres_password
  }
}

resource "kubectl_manifest" "postgres" {
  count = local.enabled ? 1 : 0

  yaml_body = yamlencode({
    apiVersion = "postgresql.cnpg.io/v1"
    kind       = "Cluster"

    metadata = {
      namespace = local.namespace
      name      = "${local.name}-db"
    }

    spec = {
      instances = 2

      primaryUpdateStrategy = "unsupervised"

      # Default 180s waits for long-lived clients to disconnect before a
      # switchover, refusing new connections the whole time (e.g. node drains).
      smartShutdownTimeout = 15

      # Lifts the instances out of BestEffort, which Talos' OOM handler kills first.
      # No limit: a spike should borrow memory, not kill the database.
      resources = {
        requests = {
          memory = "256Mi"
        }
      }

      storage = {
        storageClass = var.data_storage_class
        size         = "10Gi"
      }

      postgresql = {
        parameters = {
          # CNPG defaults to 5min, forcing a 16MB WAL segment switch even
          # when idle (~5GB/day/instance, x Longhorn replicas). Nothing
          # consumes the WAL archive; restore a timeout if one ever does.
          archive_timeout = "0"
        }
      }

      bootstrap = {
        initdb = {
          owner = local.postgres_username
          secret = {
            name = local.postgres_secret
          }
        }
      }

      managed = {
        roles = [
          {
            name   = local.woodpecker_postgres_username
            ensure = "present"
            login  = true
            passwordSecret = {
              name = local.woodpecker_postgres_secret
            }
          }
        ]
      }
    }
  })
}
