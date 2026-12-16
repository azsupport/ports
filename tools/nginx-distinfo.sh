#!/bin/sh
# nginx-distinfo.sh - the archive of nginx in the distinfo of each module package of www/nginx.
# A module package (www/nginx-<module>) has a distinfo of its own: the archive of nginx and those
# of its module (www/nginx/Makefile, DISTINFO_FILE), so that a new version of a module changes its
# directory alone. After a new nginx (make makesum in www/nginx), this writes into each of them the
# lines of nginx-<version>.tar.gz of www/nginx/distinfo, and into that of www/nginx-stream those
# of geoip2 (its stream module, of the commit of the core), with the TIMESTAMP of www/nginx/distinfo;
# the other lines stay as they are. No makefile names it outside a comment: it is in the hash of no
# port (tools/build.sh, port_files).
#
# Usage (from anywhere; the tree is the one this script is in):
#   sh tools/nginx-distinfo.sh           write them, each distinfo it changes said
#   sh tools/nginx-distinfo.sh --check   say each distinfo that is not so, exit 1 when one is not
# Exit status: 0 done (or all as they should be), 1 --check found one to write, 2 usage or setup.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -eu
top="$(cd "$(dirname "$0")/.." && pwd)"
m="$top/www/nginx/distinfo"
check=0
case "${1:-}" in
    --check) check=1 ;;
    "") ;;
    *) echo "usage: sh tools/nginx-distinfo.sh [--check]" >&2; exit 2 ;;
esac
[ -f "$m" ] || { echo "nginx-distinfo: no $m" >&2; exit 2; }
ts="$(grep '^TIMESTAMP ' "$m" || :)"
ngx="$(grep -E '^(SHA256|SIZE) \(nginx-[0-9.]+\.tar\.gz\) = ' "$m" || :)"
geo="$(grep -E '^(SHA256|SIZE) \(leev-ngx_http_geoip2_module-[^)]*_GH0\.tar\.gz\) = ' "$m" || :)"
[ "$(printf '%s\n' "$ngx" | grep -c .)" = 2 ] || { echo "nginx-distinfo: $m has not the SHA256 and SIZE of nginx-<version>.tar.gz" >&2; exit 2; }
[ "$(printf '%s\n' "$geo" | grep -c .)" = 2 ] || { echo "nginx-distinfo: $m has not the SHA256 and SIZE of geoip2" >&2; exit 2; }
bad=0
for d in "$top"/www/nginx-*/distinfo; do
    [ -f "$d" ] || continue
    case "$d" in "$top"/www/nginx-stream/distinfo) g="$geo" ;; *) g="" ;; esac
    {
        [ -z "$ts" ] || printf '%s\n' "$ts"
        printf '%s\n' "$ngx"
        [ -z "$g" ] || printf '%s\n' "$g"
        grep -v -E '^TIMESTAMP |^(SHA256|SIZE) \(nginx-[0-9.]+\.tar\.gz\) = ' "$d" |
            if [ -n "$g" ]; then grep -v -E '^(SHA256|SIZE) \(leev-ngx_http_geoip2_module-[^)]*_GH0\.tar\.gz\) = ' || :; else cat; fi
    } > "$d.new"
    if cmp -s "$d" "$d.new"; then
        rm -f "$d.new"
        continue
    fi
    if [ "$check" = 1 ]; then
        echo "${d#"$top"/}: not as www/nginx/distinfo:"
        diff "$d" "$d.new" | sed 's/^/  /' || :
        rm -f "$d.new"
        bad=1
    else
        mv "$d.new" "$d"
        echo "${d#"$top"/}: written"
    fi
done
exit "$bad"
