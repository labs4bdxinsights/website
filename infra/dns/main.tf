terraform {
  required_version = ">= 1.6, < 2"
  required_providers {
    ovh = {
      source  = "ovh/ovh"
      version = "~> 2.0"
    }
  }
}

provider "ovh" {
  endpoint = "ovh-eu"
}

variable "records" {
  description = "Enregistrements web existants à importer, avec leur TTL OVH."
  type = map(object({
    subdomain = string
    type      = string
    target    = string
    ttl       = number
  }))
}

resource "ovh_domain_zone_record" "web" {
  for_each  = var.records
  zone      = "bdxinsights.com"
  subdomain = each.value.subdomain
  fieldtype = each.value.type
  target    = each.value.target
  ttl       = each.value.ttl

  lifecycle {
    prevent_destroy = true
  }
}
