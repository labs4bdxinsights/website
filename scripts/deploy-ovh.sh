#!/usr/bin/env bash
set -euo pipefail
: "${OVH_HOST:?}" "${OVH_USER:?}" "${WP_ROOT:?}" "${OVH_KEY:?}" "${OVH_KNOWN_HOSTS:?}" "${GITHUB_SHA:?}"
port=${OVH_PORT:-22}
[[ $OVH_HOST =~ ^[a-zA-Z0-9][a-zA-Z0-9.-]*$ && $OVH_USER =~ ^[a-zA-Z0-9_][a-zA-Z0-9_-]*$ ]]
[[ $port =~ ^[0-9]{1,5}$ && $WP_ROOT =~ ^/[a-zA-Z0-9_./-]+$ && $GITHUB_SHA =~ ^[0-9a-f]{40}$ ]]

umask 077
ssh_dir=$(mktemp -d)
trap 'rm -rf "$ssh_dir"' EXIT
printf '%s\n' "$OVH_KEY" > "$ssh_dir/key"
printf '%s\n' "$OVH_KNOWN_HOSTS" > "$ssh_dir/known_hosts"
unset OVH_KEY OVH_KNOWN_HOSTS

remote="sh -c '$(sed "s/'/'\\\\''/g" scripts/install-theme.sh)' -- '$WP_ROOT' '$GITHUB_SHA'"
ssh -p "$port" -i "$ssh_dir/key" -o IdentitiesOnly=yes -o BatchMode=yes \
    -o StrictHostKeyChecking=yes -o UserKnownHostsFile="$ssh_dir/known_hosts" \
    -o ConnectTimeout=15 "$OVH_USER@$OVH_HOST" "$remote" < build/bdx-insights.tar.gz

release=$(curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
    --max-time 20 "https://bdxinsights.com/wp-content/themes/bdx-insights/dist/release.txt?sha=$GITHUB_SHA")
if [[ $release != "$GITHUB_SHA" ]]; then
    printf '%s\n' 'La version HTTP ne correspond pas au commit déployé.' >&2
    exit 1
fi
