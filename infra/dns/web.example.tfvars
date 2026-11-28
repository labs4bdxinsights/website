# Relever les TTL dans OVH et adapter les valeurs avant le premier plan.
records = {
  apex_a    = { subdomain = "", type = "A", target = "145.239.37.162", ttl = 3600 }
  apex_aaaa = { subdomain = "", type = "AAAA", target = "2001:41d0:301::30", ttl = 3600 }
  www_a     = { subdomain = "www", type = "A", target = "145.239.37.162", ttl = 3600 }
  www_aaaa  = { subdomain = "www", type = "AAAA", target = "2001:41d0:301::30", ttl = 3600 }
}
