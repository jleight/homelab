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
    })
  })

  validation {
    condition     = length(var.archive.brokers) > 0
    error_message = "At least one broker is required."
  }

  validation {
    condition     = length(var.archive.web.users) > 0
    error_message = "At least one web user is required."
  }
}
