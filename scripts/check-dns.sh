#!/usr/bin/env bash
set -euo pipefail
domain=${1:-bdxinsights.com}
expected_ipv4=${2:-145.239.37.162}
expected_ipv6=${3:-2001:41d0:301::30}

for host in "$domain" "www.$domain"; do
    ipv4=$(dig +short "$host" A)
    ipv6=$(dig +short "$host" AAAA)
    printf '%s\n  A: %s\n  AAAA: %s\n' "$host" "$ipv4" "$ipv6"
    grep -Fxq "$expected_ipv4" <<< "$ipv4"
    grep -Fxq "$expected_ipv6" <<< "$ipv6"
    curl --fail --silent --show-error --location --proto '=https' \
        --proto-redir '=https' --max-time 20 --output /dev/null \
        --write-out 'HTTPS %{http_code} %{url_effective}\n' "https://$host/"
done
dig +short "$domain" NS
