#!/bin/sh
# repo-deps-check.sh - the run dependencies of the packages of a repository of pkg against
# its packages (aZ, 26.11.2026 13:09: «Делаем его самодостаточным — лишние зависимости
# убираем, нужные собираем у нас.»): each dependency of each package of its catalog (the
# deps of packagesite.yaml: a name and an origin) is to be a package of the repository
# (the same name and origin), pkg too: ports-mgmt/pkg is a port of this tree (aZ, 12.12.2026
# 23:32), so net-snmp, which links libpkg.so, has the pkg of the repository (until then pkg
# was the one exception, aZ 26.11.2026 13:40: the libpkg.so of the pkg of FreeBSD, checked
# against the pkg of the build). A warning only, for now (aZ, 26.11.2026): the list.
# And OpenSSL (DEFAULT_VERSIONS ssl=openssl of tools/make.conf.in since 12.12.2026, aZ 18:32:
# «линукуем на порт все что требуюет у нас ссл вместо базы»; 23:23: «линкуй весь ссл на наш порт
# openssl»): a package that needs a libssl.so.N or libcrypto.so.N no package of the repository
# provides (its shlibs_required against the shlibs_provided of all) links the OpenSSL of the base
# system, not that of security/openssl: a FAIL since 14.12.2026 (a warning before), with the
# packages, and the summary FAIL, which tools/report.sh counts as a failed check (no publish).
# The one exception is pkg (the list ssl_base below, each name with its reason; 13.12.2026): the
# package pkg can depend on no package, so it takes the OpenSSL of the base system as the official
# one (ports-mgmt/pkg/Makefile).
#
# Usage: sh tools/repo-deps-check.sh <repository>
#   <repository>: the directory of the repository (its catalog packagesite.pkg, or .txz
#   or .tzst of an older pkg), or the file packagesite.yaml of a catalog
#
# The lines it writes, then the summary as the last line (the workflows put that one
# into results/checks.txt and the others into results/repo-deps.txt):
#   WARN <name> (<origin>): no package of the repository; needed by <packages>
#   WARN <name> (<origin>): the repository has <name> of <other origin>; needed by <packages>
#   FAIL ssl: <package> needs <SONAMEs>, an OpenSSL no package of the repository provides
#     (that of the base system)
#   EXCEPT ssl: <package> needs <SONAMEs>, the OpenSSL of the base system: <the reason>
#   repo-deps: OK (<n> packages, ... every run dependency is a package of the repository)
#   repo-deps: WARN (<k> run dependencies are no packages of the repository: <names>; ...)
#   repo-deps: FAIL (<k> packages on the OpenSSL of the base system: <names>; ...)
# FreeBSD /bin/sh and its base utilities (tar of libarchive reads the zstd of the catalog;
# GNU tar with zstd does too); the catalog is read with awk (one JSON object a line).
# Exit status: 0 (also with a WARN), 1 with a FAIL, 2 when the catalog cannot be read or a
# wrong call.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
# the packages that may take the OpenSSL of the base system: <name>|<the reason>, one a line
ssl_base='pkg|the package pkg can depend on no package (pkg(7) bootstraps it alone, the official port registers it with its own pkg-static, pkg upgrades itself before the others), as the official package (ports-mgmt/pkg/Makefile)'
[ $# -eq 1 ] || { echo "usage: sh tools/repo-deps-check.sh <repository directory | packagesite.yaml>" >&2; exit 2; }
tmp="$(mktemp -d "${TMPDIR:-/tmp}/repo-deps-check.XXXXXX")" || { echo "repo-deps-check: no temporary directory" >&2; exit 2; }
trap 'rm -rf "$tmp"' EXIT
trap 'exit 2' HUP INT TERM

if [ -d "$1" ]; then
    cat=""
    for c in packagesite.pkg packagesite.tzst packagesite.txz; do
        [ -f "$1/$c" ] && { cat="$1/$c"; break; }
    done
    [ -n "$cat" ] || { echo "repo-deps: SKIP (no catalog packagesite.pkg in $1)"; exit 2; }
    tar -xOf "$cat" packagesite.yaml > "$tmp/site" 2> "$tmp/err" ||
        { echo "repo-deps: SKIP ($cat does not unpack: $(tail -n 1 "$tmp/err"))"; exit 2; }
elif [ -f "$1" ]; then
    cat "$1" > "$tmp/site" || exit 2
else
    echo "repo-deps: SKIP (no repository $1)"; exit 2
fi
[ -s "$tmp/site" ] || { echo "repo-deps: SKIP (an empty catalog: $1)"; exit 2; }

# the catalog into four lists: the packages (<name> <origin>), their dependencies
# (<package> <name> <origin>), the SONAMEs libssl.so.N and libcrypto.so.N they need (<package>
# <SONAME>) and those they provide (<SONAME>).
# A string of JSON holds no unescaped quote, so "name":" and "origin":" first match the
# fields of the package (they come before deps), and a dependency is
# "<name>":{"origin":"<origin>","version":"<version>"} in "deps":{...}
awk -v P="$tmp/pkgs" -v D="$tmp/deps" -v R="$tmp/sslreq" -v V="$tmp/sslprov" '
function field(k,    re) {
    re = "\"" k "\":\"[^\"]*\""
    if (!match($0, re)) return ""
    return substr($0, RSTART + length(k) + 4, RLENGTH - length(k) - 5)
}
{
    n = field("name"); o = field("origin")
    if (n == "") next
    print n, o > P
    if (match($0, /"deps":[{]("[^"]*":[{][^}]*[}],?)*[}]/)) {
        d = substr($0, RSTART + 8, RLENGTH - 9)
        c = split(d, part, /[}],?/)
        for (i = 1; i <= c; i++) {
            if (part[i] == "") continue
            dn = part[i]; sub(/^"/, "", dn); sub(/".*/, "", dn)
            do_ = part[i]
            if (!sub(/.*"origin":"/, "", do_)) do_ = "?"
            sub(/".*/, "", do_)
            print n, dn, do_ > D
        }
    }
    if (match($0, /"shlibs_required":\[[^]]*\]/)) {
        s = substr($0, RSTART + 19, RLENGTH - 20)
        c = split(s, lib, /,/)
        for (i = 1; i <= c; i++) {
            l = lib[i]; gsub(/"/, "", l)
            if (l ~ /^lib(ssl|crypto)\.so\.[0-9]+$/) print n, l > R
        }
    }
    if (match($0, /"shlibs_provided":\[[^]]*\]/)) {
        s = substr($0, RSTART + 19, RLENGTH - 20)
        c = split(s, lib, /,/)
        for (i = 1; i <= c; i++) {
            l = lib[i]; gsub(/"/, "", l)
            if (l ~ /^lib(ssl|crypto)\.so\.[0-9]+$/) print l > V
        }
    }
}' "$tmp/site"
[ -s "$tmp/pkgs" ] || { echo "repo-deps: SKIP (no package in the catalog of $1)"; exit 2; }
touch "$tmp/deps" "$tmp/sslreq" "$tmp/sslprov"
np="$(wc -l < "$tmp/pkgs" | tr -d ' ')"
nd="$(awk '{ print $1 }' "$tmp/deps" | sort -u | wc -l | tr -d ' ')"

# the dependencies that are no packages of the repository, each with the packages that
# need it
awk 'NR == FNR { o[$1] = $2; next }
    !($2 in o) { k = $2 " (" $3 "): no package of the repository"; miss[k] = miss[k] " " $1; next }
    o[$2] != $3 { k = $2 " (" $3 "): the repository has " $2 " of " o[$2]; miss[k] = miss[k] " " $1 }
    END { for (k in miss) print k ";" miss[k] }' "$tmp/pkgs" "$tmp/deps" | LC_ALL=C sort |
    while IFS=';' read -r what who; do
        echo "WARN $what; needed by$(printf '%s\n' $who | LC_ALL=C sort -u | tr '\n' ' ' | sed 's/ $//; s/^/ /')"
    done > "$tmp/warn"

# OpenSSL: the SONAMEs of libssl and libcrypto no package of the repository provides, a FAIL
# but for the packages of ssl_base (FILENAME, not NR == FNR: the list of the provided ones is
# empty before the switch; the exceptions, <name>|<reason>, come as a third file)
printf '%s\n' "$ssl_base" | grep . > "$tmp/sslbase" || :
awk 'FILENAME == ARGV[1] { p[$1] = 1; next }
    FILENAME == ARGV[2] { i = index($0, "|"); if (i > 1) why[substr($0, 1, i - 1)] = substr($0, i + 1); next }
    !($2 in p) { need[$1] = need[$1] " " $2 }
    END { for (k in need)
              if (k in why) print "EXCEPT ssl: " k " needs" need[k] ", the OpenSSL of the base system: " why[k]
              else print "FAIL ssl: " k " needs" need[k] ", an OpenSSL no package of the repository provides (that of the base system)" }' \
    "$tmp/sslprov" "$tmp/sslbase" "$tmp/sslreq" | LC_ALL=C sort > "$tmp/sslline"

cat "$tmp/warn" "$tmp/sslline"
nw="$(grep -c . "$tmp/warn")"
sf="$(grep -c '^FAIL ssl: ' "$tmp/sslline")"
se="$(sed -n 's/^EXCEPT ssl: \([^ ]*\) .*/\1/p' "$tmp/sslline" | tr '\n' ' ' | sed 's/ $//')"
sinfo=""
[ "$sf" = 0 ] || sinfo="; $sf packages on the OpenSSL of the base system: $(sed -n 's/^FAIL ssl: \([^ ]*\) .*/\1/p' "$tmp/sslline" | tr '\n' ' ' | sed 's/ $//')"
einfo=""
[ -z "$se" ] || einfo="; on the OpenSSL of the base system as an exception: $se"
names="$(sed -n 's/^WARN \([^ ]*\) .*/\1/p' "$tmp/warn" | LC_ALL=C sort -u | tr '\n' ' ' | sed 's/ $//')"
if [ "$sf" != 0 ]; then
    echo "repo-deps: FAIL ($nw run dependencies of the $np packages are no packages of the repository${names:+: $names}$sinfo$einfo; results/repo-deps.txt)"
    exit 1
elif [ "$nw" = 0 ]; then
    echo "repo-deps: OK ($np packages, $nd with run dependencies: every one is a package of the repository; no OpenSSL of the base system${se:+ but that of $se, the exception}${se:+: results/repo-deps.txt})"
else
    echo "repo-deps: WARN ($nw run dependencies of the $np packages are no packages of the repository${names:+: $names}$einfo; results/repo-deps.txt)"
fi
exit 0
