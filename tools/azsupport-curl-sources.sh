#!/bin/sh
# azsupport-curl-sources.sh - the sources of the bundled curl of the package azsupport: the curl
# release of azsupport/azsupport/files/curl.conf and the libraries it needs
# (azsupport/azsupport/files/curl-deps.conf). Moved from tools/curl-sources.sh of
# https://github.com/azsupport/php-src (08.11.2026), which keeps its own for the
# ext/curl of the PHP tarballs (tools/sync.sh there).
#
# Usage: sh tools/azsupport-curl-sources.sh [--only <name>] [<target>] <dir>
#
# Puts curl into <dir>/libcurl and every library into <dir>/deps/<name>, from the
# release files, checked against the SHA-256 of the conf (that of the distinfo of
# the FreeBSD port; of the upstream release file while one is taken before its port
# for a security fix), without their top directory, with
# files/curl/<name>-<version>.patch where there is one, and writes
# <dir>/deps/VERSIONS ("name version SHA-256 distfile", files/curl/build-libcurl.sh
# rebuilds when it changes). Without <target>: the curl of the last line of
# curl.conf. --only <name>: that one alone, a library of curl-deps.conf (libpsl with
# psl-list, its list) or curl, for the port of one library (tools/azsupport-build.sh
# --lib <name>); without it all of them, for the static tree (--static).
# tools/azsupport-build.sh runs it for the curl of /usr/local/azsupport. The confs
# and patches: AZSUPPORT_FILESDIR (default azsupport/azsupport/files of this tree).
#
# Two changes to the releases, both for a build with only cc and make:
#   - libpsl gets src/suffixes_dafsa.h, the built-in list, made here with its
#     psl-make-dafsa (python3) from the list of psl-list (freebsd-ports
#     dns/public_suffix_list, newer than the one of the release); the name of a
#     file to look for at run time is left empty, so that libpsl uses the built-in
#     list only (psl-make-dafsa writes the base name of its input, which
#     psl_latest() would look for in the current directory);
#   - libpsl/fuzz (46 MB of fuzzing data) and brotli/tests (its test scripts) are
#     left out.
#
# Downloads are kept in CURL_DISTFILES (default ${TMPDIR:-/tmp}/curl-distfiles);
# a release file that cannot be downloaded is taken from the distfile cache of
# FreeBSD (distcache.freebsd.org). Needs curl, tar (bsdtar, or GNU tar with xz,
# gzip, zstd and lzip), patch and python3.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -eu
files="${AZSUPPORT_FILESDIR:-$(cd "$(dirname "$0")/.." && pwd)/azsupport/azsupport/files}"
curl_conf="$files/curl.conf"
deps_conf="$files/curl-deps.conf"
patches="$files/curl"
only=""
if [ "${1:-}" = "--only" ]; then
    [ $# -ge 2 ] && [ -n "$2" ] || { echo "usage: sh tools/azsupport-curl-sources.sh [--only <name>] [<target>] <dir>" >&2; exit 2; }
    only="$2"; shift 2
fi
case $# in
    1) target="" dir="$1" ;;
    2) target="$1" dir="$2" ;;
    *) echo "usage: sh tools/azsupport-curl-sources.sh [--only <name>] [<target>] <dir>" >&2; exit 2 ;;
esac
# wanted <name>: the release of <name> is unpacked (all of them without --only; psl-list
# with libpsl, whose built-in list it is)
wanted() {
    [ -z "$only" ] || [ "$1" = "$only" ] || { [ "$1" = psl-list ] && [ "$only" = libpsl ]; }
}
if [ -n "$only" ] && [ "$only" != curl ] &&
    ! awk -v n="$only" '!/^#/ && NF >= 7 && $1 == n { f = 1 } END { exit !f }' "$deps_conf"; then
    echo "curl-sources: --only $only: neither curl nor a library of $deps_conf" >&2
    exit 1
fi
cache="${CURL_DISTFILES:-${TMPDIR:-/tmp}/curl-distfiles}"
mkdir -p "$cache" "$dir"

sha256_of() { if command -v sha256sum >/dev/null 2>&1; then sha256sum < "$1" | cut -c1-64; else sha256 -q "$1"; fi; }

# fetch <distfile> <sha256> <url>: the release file in the cache, checked
fetch() {
    f="$cache/$(printf '%s' "$1" | tr / _)"
    if [ ! -f "$f" ] || [ "$(sha256_of "$f")" != "$2" ]; then
        rm -f "$f"
        curl -fsSL --retry 3 -o "$f.part" "$3" ||
            curl -fsSL --retry 3 -o "$f.part" "https://distcache.freebsd.org/ports-distfiles/$1" ||
            { rm -f "$f.part"; echo "curl-sources: cannot download $3" >&2; return 1; }
        mv "$f.part" "$f"
    fi
    if [ "$(sha256_of "$f")" != "$2" ]; then
        echo "curl-sources: SHA-256 mismatch: $3 ($1)" >&2
        return 1
    fi
    printf '%s' "$f"
}

# unpack <file> <dir>: without the top directory of the archive
unpack() {
    rm -rf "$2"
    mkdir -p "$2"
    if command -v bsdtar >/dev/null 2>&1; then
        bsdtar -xf "$1" -C "$2" --strip-components 1
    elif tar --version 2>/dev/null | grep -q bsdtar; then
        tar -xf "$1" -C "$2" --strip-components 1
    else
        case "$1" in
            *.zst) zstd -dcq "$1" ;;
            *.lz) lzip -dc "$1" ;;
            *.xz) xz -dc "$1" ;;
            *.bz2) bzip2 -dc "$1" ;;
            *) gzip -dc "$1" ;;
        esac | tar -xf - -C "$2" --strip-components 1
    fi
}

# patch_in <dir> <patch>: a patch of files/curl, -p0 as the ports have them
patch_in() {
    [ -f "$2" ] || return 0
    (cd "$1" && patch -p0 -N -s -f < "$2") || { echo "curl-sources: ${2##*/} does not apply" >&2; return 1; }
}

# curl
cv=""
if wanted curl; then
    if [ -n "$target" ]; then
        set -- $(awk -v t="$target" '$1 == t { print $2, $3, $4 }' "$curl_conf")
    else
        set -- $(awk '!/^#/ && NF >= 4 { v = $2; u = $3; s = $4 } END { print v, u, s }' "$curl_conf")
    fi
    [ $# = 3 ] || { echo "curl-sources: no curl for ${target:-any target} in $curl_conf" >&2; exit 1; }
    cv="$1" cu="$2" cs="$3"
    f="$(fetch "${cu##*/}" "$cs" "$cu")"
    unpack "$f" "$dir/libcurl"
    patch_in "$dir/libcurl" "$patches/curl-$cv.patch"
else
    echo "curl-sources: --only $only: not curl"
fi

# the libraries
rm -rf "$dir/deps"
mkdir -p "$dir/deps"
: > "$dir/deps/VERSIONS"
awk '!/^#/ && NF >= 7 { print $1, $2, $5, $6, $7 }' "$deps_conf" | while read -r n v df s u; do
    wanted "$n" || continue
    f="$(fetch "$df" "$s" "$u")"
    unpack "$f" "$dir/deps/$n"
    patch_in "$dir/deps/$n" "$patches/$n-$v.patch"
    printf '%s %s %s %s\n' "$n" "$v" "$s" "$df" >> "$dir/deps/VERSIONS"
done
for n in c-ares nghttp2 brotli zstd libidn2 libpsl libssh2 psl-list; do
    wanted "$n" || continue
    [ -d "$dir/deps/$n" ] || { echo "curl-sources: $n is not in $deps_conf" >&2; exit 1; }
done

# brotli: its test scripts out
if wanted brotli; then rm -rf "$dir/deps/brotli/tests"; fi
# libpsl: the built-in list from psl-list, no file looked for at run time
if wanted libpsl; then
    psl="$dir/deps/libpsl"
    rm -rf "$psl/fuzz"
    python3 -I "$psl/src/psl-make-dafsa" --output-format=cxx+ \
        "$dir/deps/psl-list/public_suffix_list.dat" "$psl/src/suffixes_dafsa.h.new"
    sed 's/^static const char _psl_filename\[\] = ".*";$/static const char _psl_filename[] = "";/' \
        "$psl/src/suffixes_dafsa.h.new" > "$psl/src/suffixes_dafsa.h"
    rm -f "$psl/src/suffixes_dafsa.h.new"
    grep -q '^static const char _psl_filename\[\] = "";$' "$psl/src/suffixes_dafsa.h" ||
        { echo "curl-sources: no _psl_filename in the output of psl-make-dafsa" >&2; exit 1; }
fi

libs="$(awk '{ printf "%s%s %s", (NR > 1 ? ", " : ""), $1, $2 }' "$dir/deps/VERSIONS")"
echo "curl-sources: ${cv:+curl $cv}${cv:+${libs:+ and }}$libs in $dir${only:+ (--only $only)}"
