inputs = {
  stack = "mesh"

  mqtt = {
    renovate   = "helm"
    repository = "https://vernemq.github.io/docker-vernemq"
    chart      = "vernemq"
    version    = "2.2.1"

    auth = {
      renovate = "docker"
      image    = "python"
      version  = "3.15-slim"
    }
  }

  meshtender = {
    image = "ghcr.io/meshtender/meshtender"
    tag   = "main"

    replicas = 2

    hosts = {
      root     = "meshtender.com"
      www      = "www.meshtender.com"
      auth     = "auth.meshtender.com"
      primary  = "app.meshtender.com"
      api      = "api.meshtender.com"
      firmware = "firmware.meshtender.com"
    }

    mail = {
      from     = "MeshTender <support@mail.meshtender.com>"
      reply_to = "MeshTender Support <support@meshtender.com>"
    }

    firmware = {
      nginx = {
        renovate = "docker"
        image    = "docker.io/nginxinc/nginx-unprivileged"
        version  = "1.31.7-alpine"
      }
    }
  }
}
