variable "vault" {
  description = "The name of the 1Password vault containing Terraform secrets."
  type        = string
  default     = "Terraform"
}

variable "archive" {
  description = "Settings for meshcore-archive, which records MeshCore observer traffic from MQTT brokers into Parquet."
  type = object({
    # Holds the raw segments and the Parquet archive. SMB, since the data is
    # append-only, rarely read, and should sit on the NAS rather than SSD.
    storage_class = string

    # Brokers to record, keyed by the name stored with each message, so keep
    # the keys stable. Each item is a 1Password Login item holding the
    # broker's URL (tcp://, ssl://, ws:// or wss://), username and password.
    brokers = map(object({
      item   = string
      topics = optional(list(string), ["meshcore/#"])
    }))

    # The public query page and Parquet files, behind basic auth.
    web = object({
      gateway_refs = list(object({
        namespace   = string
        name        = string
        sectionName = string
      }))
      gateway_domain = string
      subdomain      = optional(string, "meshcore-archive")

      # One login per person or agent. Each gets a generated password in a
      # 1Password Login item titled "MeshCore Archive - <user>".
      users = set(string)

      # Describes the mesh for the views and docs the server publishes. Public
      # is always included. Hashtag channels ("#name") derive their key from
      # the name; any other channel names a 1Password item whose password is
      # its hex key, so private keys stay out of this (public) repository.
      archive = optional(object({
        description          = optional(string)
        time_zone            = optional(string, "UTC")
        region_time_zones    = optional(map(string), {})
        publish_channel_keys = optional(bool, true)
        default_regions      = optional(set(string), [])
        region_names         = optional(map(string), {})
        channels = optional(list(object({
          name = string
          item = optional(string)
        })), [])
      }), {})
    })
  })

  validation {
    condition     = length(var.archive.brokers) > 0
    error_message = "At least one broker is required."
  }

  validation {
    condition = alltrue([
      for c in var.archive.web.archive.channels :
      startswith(c.name, "#") || c.item != null
    ])
    error_message = "A channel that isn't a hashtag channel needs an item holding its key."
  }

  validation {
    condition     = length(var.archive.web.users) > 0
    error_message = "At least one web user is required."
  }
}

variable "corescope" {
  description = "Settings for CoreScope, the public MeshCore map, which reads observer traffic from the mesh stack's broker. Everything that isn't secret or computed is in the committed config.yaml."
  type = object({
    # Holds the Litestream replica. SMB, so it sits on the NAS and survives
    # the pod; the SQLite working copy itself is on an emptyDir.
    backup_storage_class = string

    gateway_refs = list(object({
      namespace   = string
      name        = string
      sectionName = string
    }))
    gateway_hostnames = list(string)

    # A 1Password Login item holding the broker's URL (tcp:// or mqtt://),
    # username and password. The mesh stack's mqtt unit writes it.
    mqtt = optional(object({
      item = optional(string, "VerneMQ - core_scope")
    }), {})
  })
}
