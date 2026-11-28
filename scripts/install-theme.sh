#!/bin/sh
set -eu
root=$1
test -f "$root/wp-load.php"
themes="$root/wp-content/themes"
test -d "$themes"
cd "$themes"
umask 022

lock=.bdx-insights-deploy-lock
mkdir "$lock"
stage=
moved=no
cleanup() {
    result=$?
    if [ "$moved" = yes ] && [ ! -e bdx-insights ]; then
        mv .bdx-insights-previous bdx-insights || true
    fi
    if [ -n "$stage" ]; then rm -rf "$stage"; fi
    rmdir "$lock"
    exit "$result"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

stage=$(mktemp -d .bdx-insights-stage.XXXXXX)
tar -xzf - -C "$stage"
test -f "$stage/bdx-insights/style.css"
test -f "$stage/bdx-insights/dist/index.html"
printf '%s\n' "$2" > "$stage/bdx-insights/dist/release.txt"

if [ -e bdx-insights ] || [ -L bdx-insights ]; then
    test -d bdx-insights
    test ! -L bdx-insights
    rm -rf .bdx-insights-previous
    mv bdx-insights .bdx-insights-previous
    moved=yes
fi
mv "$stage/bdx-insights" bdx-insights
