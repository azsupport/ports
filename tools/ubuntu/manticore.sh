#!/bin/sh
# tools/ubuntu/manticore.sh - Manticore Search 14 or 32 for Ubuntu 24.04 and 22.04 and Debian
# 13 and 12 (amd64), the packages azsupport-manticore<line> and azsupport-manticore<line>-columnar
# (tools/ubuntu/manticore-deb.sh) of the apt repository https://deb.azsupport.dev (aZ,
# 04.12.2026: «и мантикоры14 сделай билд на дебияна и убунты, как с ней разберёшься сделаем
# для 32»): what the FreeBSD ports textproc/manticore<line> and textproc/manticore<line>-columnar
# of this tree build, read from them (DISTVERSION, GH_TUPLE, distinfo, files/; each port sets
# its line, then includes what both lines share, textproc/manticore/Makefile.common and
# textproc/manticore-columnar/Makefile.common: what a port does not set, the common file does,
# as make reads them), with their patches, their post-patch and their cmake options, built on the
# release it is for, as tools/ubuntu/build.sh builds FFmpeg (the same flags of the level, the
# libraries of the package azbsd inside the programs, at the versions of this tree).
# What the line 32 has of its own comes from its ports too: its tuples (MC_TUPLES: cctz,
# nlohmann/json, and the API of columnar in the submodule mcl, MC_COLUMNAR_ARGS
# -DMCL_LOCAL_RUNTIME=OFF), and of its columnar libraries (MC_HNSW, MC_CMAKE_ARGS: no ONNX
# Runtime; MC_BUILDS: plain, _avx2 and _avx512, which searchd takes on a CPU with AVX-512F and
# AVX512-VPOPCNTDQ; files/ of its own; the embeddings built by cargo at build time).
#
# What is not as on FreeBSD, and why:
#   - the libraries of azsupport (tools/ubuntu/manticore.conf) are static archives of the
#     work directory, inside the programs: ICU 79.1 (its data a file of its own,
#     share/manticore/icu/icudt79l.dat), xxHash (its header, as there), zstd and expat
#     (loaded with dlopen() there, linked here), Oniguruma (the tokenizers of the
#     embeddings), each with files/deps/<name>-<version>.patch of azbsd/azbsd when there is
#     one (ICU, expat), as the FreeBSD builds and tools/ubuntu/build.sh; of the system the programs take glibc, libstdc++, libgcc_s, zlib and
#     OpenSSL (libssl3: as the FreeBSD port takes the OpenSSL of the base system, shared,
#     so that the fixes of the system reach searchd), and /usr/share/zoneinfo (tzdata);
#   - loaded when used (dlopen, as upstream and the port build it): the libcurl of the
#     system (Buddy, not packaged) and its client of MariaDB (the MySQL sources of
#     indexer): Recommends of the package, by the libraries of the -dev packages built
#     against;
#   - Boost.Context and Boost.Filesystem: the static archives of the -dev packages of the
#     system (the port: those of devel/boost-libs), in the build only;
#   - GCC of the system (11 on Ubuntu 22.04, 13 on 24.04, 12 on Debian 12, 14 on 13), as
#     tools/ubuntu/build.sh, instead of the clang 23 of the port; the programs PIE (the
#     GCC of Ubuntu and Debian makes PIE; the port: not PIE, its Boost is not PIC), RELRO
#     and BIND_NOW (-Wl,-z,relro,-z,now), libgalera too; on Debian also the defaults of
#     the GCC of Ubuntu 24.04 (-D_FORTIFY_SOURCE=3, -fstack-clash-protection,
#     -fcf-protection), as there;
#   - after the patches of the ports, those of tools/ubuntu/manticore/<line>-<tree>-*.patch,
#     what GCC needs and the clang of the port does not: 14-columnar-knn-quantizer.patch (the
#     fix of upstream 4277f4a, in the columnar of the line 32: an __m256i kept in an __m256);
#     the line 32 has none;
#   - the embeddings with the Rust of lang/rust (1.99.1): our build of its source for Linux
#     (tools/ubuntu/rust.sh, the release rust-<version>-x86_64-unknown-linux-gnu of this
#     repository; the port builds rustc on FreeBSD itself), the
#     crates of their Cargo.lock from crates.io and git (cargo checks their sums), with
#     -C target-cpu of the level; without the MKL of Intel (the columnar of the line 32 takes
#     it where it finds it; the port has none);
#   - the paths of Linux: the data /var/lib/manticore (the port: /var/db/manticore), the pid
#     files /run/manticore; the config /usr/local/etc/manticore.conf and its sample, the
#     sample of the port with these paths; the service a systemd unit (manticore.service,
#     and manticore@<name>.service with /usr/local/etc/manticore-<name>.conf for the
#     profiles of the rc.d script), tools/ubuntu/manticore-deb.sh.
#
# Usage (Ubuntu 24.04 or 22.04, Debian 13 or 12, amd64; the workflow .github/workflows/ubuntu.yml):
#   sh tools/ubuntu/manticore.sh --tools    install the build tools (apt-get; as root)
#   sh tools/ubuntu/manticore.sh [14|32]    build the line (default 14): the packages
#                                           azsupport-manticore<line>-<system>-amd64<v3|v2>.deb
#                                           and azsupport-manticore<line>-columnar-<...>.deb
#
# Environment:
#   AZSUPPORT_CPUTYPE   x86-64-v3 (default) or x86-64-v2: -march, -C target-cpu and the names
#   AZSUPPORT_CFLAGS    default -O3 -pipe (as CFLAGS of make.conf of the servers)
#   AZSUPPORT_WORK      the work directory (default /tmp/azsupport-manticore-<level>)
#   AZSUPPORT_RESULTS   the results (default ubuntu-results/ of the current directory):
#                       summary.txt, a log per part, VERSIONS, bins.txt, debs.txt
#   AZSUPPORT_OUT       where the packages go (default: the current directory)
#
# Exit status: 0 built, 1 a part failed or a check of the files, 2 usage.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
here="$(cd "$(dirname "$0")" && pwd)"
tree="$(cd "$here/../.." && pwd)"
conf="$here/manticore.conf"
deps_conf="$tree/azbsd/azbsd/files/deps.conf"
curl_deps="$tree/azbsd/azbsd/files/curl-deps.conf"
rust_port="$tree/lang/rust/Makefile"
cputype="${AZSUPPORT_CPUTYPE:-x86-64-v3}"
case "$cputype" in x86-64-v2|x86-64-v3) ;; *) echo "ubuntu/manticore: AZSUPPORT_CPUTYPE is x86-64-v3 or x86-64-v2, not $cputype" >&2; exit 2 ;; esac
level="${cputype#x86-64-}"
os_id="$(. /etc/os-release 2>/dev/null && echo "${ID:-}")"
os_ver="$(. /etc/os-release 2>/dev/null && echo "${VERSION_ID:-}")"
case "$os_id $os_ver" in
    "ubuntu 24.04"|"ubuntu 22.04") os_name="Ubuntu $os_ver" ;;
    "debian 13"|"debian 12") os_name="Debian $os_ver" ;;
    *) echo "ubuntu/manticore: Ubuntu 24.04 or 22.04, Debian 13 or 12 (amd64), not $(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-}")" >&2; exit 2 ;;
esac
sys="$os_id$os_ver"
rel="$os_id${os_ver%%.*}"

if [ "${1:-}" = "--tools" ]; then
    # build-essential (gcc, g++, make), cmake and ninja, bison and flex (the grammars of
    # searchd), pkgconf, git (cargo), zstd (the release file of zstd); the -dev packages of
    # what the programs take of the system (zlib, OpenSSL), of Boost (its static archives,
    # in the build only), and of libcurl and the client of MariaDB (dlopen: their sonames);
    # xz-utils, bzip2, curl and ca-certificates for the release files (a container of
    # Debian has none of them)
    pkgs="build-essential dpkg-dev cmake ninja-build bison flex pkgconf python3 git patch file curl ca-certificates xz-utils bzip2 zstd zlib1g-dev libssl-dev libboost-context-dev libboost-filesystem-dev libcurl4-openssl-dev libmariadb-dev libmariadb-dev-compat"
    export DEBIAN_FRONTEND=noninteractive
    # shellcheck disable=SC2086
    apt-get update -q && apt-get install -y -q --no-install-recommends $pkgs
    rc=$?
    for t in $pkgs; do dpkg -s "$t" > /dev/null 2>&1 || echo "ubuntu/manticore: package $t is not installed"; done
    exit $rc
fi
line="${1:-14}"
[ $# -le 1 ] || { echo "usage: sh tools/ubuntu/manticore.sh [--tools | 14 | 32]" >&2; exit 2; }
case "$line" in 14|32) ;; *) echo "ubuntu/manticore: the line 14 or 32, not $line" >&2; exit 2 ;; esac
port="$tree/textproc/manticore$line"
cport="$tree/textproc/manticore$line-columnar"
for f in "$conf" "$deps_conf" "$curl_deps" "$rust_port" "$port/Makefile" "$cport/Makefile" "$here/manticore-deb.sh"; do
    [ -f "$f" ] || { echo "ubuntu/manticore: no $f" >&2; exit 2; }
done

work="${AZSUPPORT_WORK:-/tmp/azsupport-manticore-$level}"
res="${AZSUPPORT_RESULTS:-$(pwd)/ubuntu-results}"
out="${AZSUPPORT_OUT:-$(pwd)}"
P="$work/prefix"
stage="$work/stage"
F=/usr/local
dist="$work/distfiles"
src="$work/src"
R="$work/rust"
ncpu="$(nproc 2>/dev/null || echo 2)"

say() { printf '[ubuntu/manticore %s] %s\n' "$(date '+%H:%M:%S')" "$*"; }
copyright="# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)"

opt="${AZSUPPORT_CFLAGS:--O3 -pipe}"
# shellcheck disable=SC2086
opt="$(printf '%s\n' $opt | grep -v -e '^-march=' -e '^-fPIC$' | tr '\n' ' ' | sed 's/ *$//')"
# as tools/ubuntu/build.sh: the level, the protections (-fno-delete-null-pointer-checks, and
# -Wformat -Werror=format-security: a printf-like call whose format is not a literal and has no
# arguments stops the build, as tools/make.conf.in builds the ports); on Debian the defaults of
# the GCC of Ubuntu 24.04 that the GCC of Debian has not
cflags="$opt -march=$cputype -fstack-protector-strong -fno-strict-aliasing -fno-delete-null-pointer-checks -Wformat -Werror=format-security"
[ "$os_id" != debian ] || cflags="$cflags -D_FORTIFY_SOURCE=3 -fstack-clash-protection -fcf-protection"
ldhard="-Wl,-z,relro,-z,now"
export CC=gcc CXX=g++
# Manticore, galera, columnar and what their cmake builds: these flags from the environment
# (the builds it runs of its own read them there, as CONFIGURE_ENV of the ports gives
# them); PIE by the GCC of the system. The libraries of azsupport (at, b_*): -fPIC too
export CFLAGS="$cflags" CXXFLAGS="$cflags" LDFLAGS="$ldhard"
# no Boost of the runner of GitHub (its images had BOOST_ROOT): that of the system alone
unset BOOST_ROOT BOOST_INCLUDEDIR BOOST_LIBRARYDIR
mkdir -p "$res" "$dist" "$src" || exit 1

# --- the ports: their variables, sources and sums ---------------------------------------
# mk_var <Makefile> <variable>: the value of an assignment (=, ?=, +=, :=; the continuation
# lines joined), the first one
mk_var() {
    awk -v v="$2" '{
        while (sub(/\\$/, "")) { s = $0; if ((getline n) > 0) $0 = s " " n; else break }
        if (match($0, "^" v "[ \t]*[?:+]?=")) { print substr($0, RLENGTH + 1); exit }
    }' "$1"
}
# mk_has <Makefile> <variable>: it is assigned there (to nothing too)
mk_has() {
    awk -v v="$2" '{
        while (sub(/\\$/, "")) { s = $0; if ((getline n) > 0) $0 = s " " n; else break }
        if (match($0, "^" v "[ \t]*[?:+]?=")) { f = 1; exit }
    } END { exit !f }' "$1"
}
# mk_master <port>: the directory of its master port (MASTERDIR of a slave), else the port
mk_master() {
    m_="$(mk_var "$1/Makefile" MASTERDIR | tr -d ' \t')"
    case "$m_" in
        "") echo "$1" ;;
        '${.CURDIR}/'*) (cd "$1/${m_#'${.CURDIR}/'}" 2> /dev/null && pwd) || { echo "ubuntu/manticore: no MASTERDIR $m_ of $1" >&2; return 1; } ;;
        *) echo "ubuntu/manticore: MASTERDIR of $1 is not understood here: $m_" >&2; return 1 ;;
    esac
}
# mk_files <port>: the makefiles of this tree make reads for it, in that order: its Makefile,
# the files it includes from the directory above it (.include "${.CURDIR:H}/<dir>/<file>":
# textproc/manticore/Makefile.common), and the Makefile of its master (MASTERDIR of a slave)
mk_files() {
    echo "$1/Makefile"
    awk '/^\.include[ \t]+"\$\{\.CURDIR:H\}\// { s = $0; sub(/^\.include[ \t]+"\$\{\.CURDIR:H\}\//, "", s); sub(/".*$/, "", s); print s }' \
        "$1/Makefile" | while read -r i_; do
        [ -f "${1%/*}/$i_" ] || { echo "ubuntu/manticore: no ${1%/*}/$i_, which $1/Makefile includes" >&2; exit 1; }
        echo "${1%/*}/$i_"
    done || return 1
    m_="$(mk_master "$1")" || return 1
    [ "$m_" = "$1" ] || echo "$m_/Makefile"
}
# pv <port> <variable>: its value as make reads it: that of the first of its makefiles that sets
# it (mk_files: a port sets what is its line, then includes the common file, which takes it)
pv() {
    for f_ in $(mk_files "$1") ; do
        if mk_has "$f_" "$2"; then
            mk_var "$f_" "$2"
            return 0
        fi
    done
}
# pexp <port> <value>: a path of make with ${.CURDIR}, ${.CURDIR:H} or a variable of the
# port at its start, expanded (${MC_COMMON}/files: ${.CURDIR:H}/manticore/files)
pexp() {
    case "$2" in
        '${.CURDIR}/'*) echo "$1/${2#'${.CURDIR}/'}" ;;
        '${.CURDIR}') echo "$1" ;;
        '${.CURDIR:H}/'*) echo "${1%/*}/${2#'${.CURDIR:H}/'}" ;;
        '${'[A-Z]*'}'*)
            n_="${2#'${'}"; r_="${n_#*'}'}"; n_="${n_%%'}'*}"
            v_="$(pv "$1" "$n_" | tr -d ' \t')"
            [ -n "$v_" ] || { echo "ubuntu/manticore: \${$n_} of $1 has no value here" >&2; return 1; }
            pexp "$1" "$v_$r_" ;;
        /*) echo "$2" ;;
        *) echo "ubuntu/manticore: the path $2 of $1 is not understood here" >&2; return 1 ;;
    esac
}
# pwords <port> <variable>: its words, each ${VAR} expanded the same way
pwords() {
    for _w in $(pv "$1" "$2"); do
        case "$_w" in
            '${'*'}') pwords "$1" "$(echo "$_w" | sed 's/^\${\(.*\)}$/\1/')" ;;
            *) echo "$_w" ;;
        esac
    done
}
# pdir <port> <variable> <name>: FILESDIR, PATCHDIR or DISTINFO_FILE as bsd.port.mk sets them:
# as its makefiles set it (textproc/manticore/Makefile.common: the files/ of both lines), else
# ${MASTERDIR}/<name> (the directory of the port, or of its master; each port has its distinfo,
# and the columnar ports their patches)
pdir() {
    v_="$(pv "$1" "$2" | tr -d ' \t')"
    case "$v_" in
        "") m_="$(mk_master "$1")" && echo "$m_/$3" ;;
        *) pexp "$1" "$v_" ;;
    esac
}
# gh_sum <distinfo> <account> <project> <tag>: the SHA-256 of its distfile
# (<subdir>/<account>-<project>-[<version>-]<tag>_GH0.tar.gz)
gh_sum() {
    awk -v a="$2-$3-" -v t="$4_GH0.tar.gz" '/^SHA256 \(/ {
        f = $2; sub(/^\(/, "", f); sub(/\)$/, "", f); sub(/^[^\/]*\//, "", f)
        if (index(f, a) == 1 && (f == a t || substr(f, length(f) - length(t)) == "-" t)) { print $4; exit }
    }' "$1"
}
# src_* <name>: the fields of a line of manticore.conf
src_ver() { awk -v n="$1" '$1 == n { print $2 }' "$conf"; }
src_file() { awk -v n="$1" '$1 == n { print $3 }' "$conf"; }
src_sha() { awk -v n="$1" '$1 == n { print $4 }' "$conf"; }
src_urls() { awk -v n="$1" '$1 == n { print $5 }' "$conf"; }

mc_ver="$(pv "$port" DISTVERSION | tr -d ' \t')"
mc_acc="$(pv "$port" GH_ACCOUNT | tr -d ' \t')"
mc_proj="$(pv "$port" GH_PROJECT | tr -d ' \t')"
mc_tuples="$(pwords "$port" GH_TUPLE)"
col_ver="$(pv "$cport" DISTVERSION | tr -d ' \t')"
col_acc="$(pv "$cport" GH_ACCOUNT | tr -d ' \t')"
col_proj="$(pv "$cport" GH_PROJECT | tr -d ' \t')"
col_tag="$(pv "$cport" GH_TAGNAME | tr -d ' \t')"
col_tuples="$(pwords "$cport" GH_TUPLE)"
# the builds of the columnar libraries (plain, _avx2; the line 32 _avx512 too)
col_builds="$(pwords "$cport" MC_BUILDS | tr '\n' ' ' | sed 's/ *$//')"
for v in mc_ver mc_acc mc_proj mc_tuples col_ver col_acc col_proj col_tag col_tuples col_builds; do
    eval "x=\${$v}"
    [ -n "$x" ] || { echo "ubuntu/manticore: no $v in the Makefiles of $port and $cport (and of their masters)" >&2; exit 2; }
done
case " $col_builds " in *" plain "*) ;; *) echo "ubuntu/manticore: MC_BUILDS of $cport without plain: $col_builds" >&2; exit 2 ;; esac
# the options of the line: the cmake options of the columnar libraries (MC_CMAKE_ARGS: the line
# 32 without ONNX Runtime), and where Manticore takes the API of columnar from: the sources of
# the port (MC_COLUMNAR_ENV, COLUMNAR_LOCATOR: the line 14) or its submodule mcl
# (MC_COLUMNAR_ARGS -DMCL_LOCAL_RUNTIME=OFF: the line 32; its libraries are those of the port
# -columnar)
col_cmake_args="$(pwords "$cport" MC_CMAKE_ARGS | tr '\n' ' ' | sed 's/ *$//')"
mc_col_args="$(pwords "$port" MC_COLUMNAR_ARGS | tr '\n' ' ' | sed 's/ *$//')"
mc_col_env="$(pv "$port" MC_COLUMNAR_ENV | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
case "$mc_col_env" in
    "") mc_locator="" ;;
    'COLUMNAR_LOCATOR="SOURCE_DIR ${MC_DEPS}/'*'"')
        mc_locator="$(echo "$mc_col_env" | sed 's|^COLUMNAR_LOCATOR="SOURCE_DIR \${MC_DEPS}/\(.*\)"$|\1|')" ;;
    *) echo "ubuntu/manticore: MC_COLUMNAR_ENV of $port is not understood here: $mc_col_env" >&2; exit 2 ;;
esac
# their files/, patches and distinfo
pfiles="$(pdir "$port" FILESDIR files)" && ppatches="$(pdir "$port" PATCHDIR files)" &&
    pdistinfo="$(pdir "$port" DISTINFO_FILE distinfo)" && cpatches="$(pdir "$cport" PATCHDIR files)" &&
    cdistinfo="$(pdir "$cport" DISTINFO_FILE distinfo)" || exit 2
for f in "$pdistinfo" "$cdistinfo" "$pfiles/manticore.conf.sample" "$pfiles/galera-local.cmake.in"; do
    [ -f "$f" ] || { echo "ubuntu/manticore: no $f" >&2; exit 2; }
done
# their EXTRA_PATCHES, the paths make gives them (a patch of one line alone: the line 14,
# textproc/manticore14/files/extra-patch-CMakeLists.txt, which 32.2.18 has upstream); <file>:-p<n>
# is not taken here
pextra="$(for w_ in $(pwords "$port" EXTRA_PATCHES); do pexp "$port" "$w_" || exit 1; done)" &&
    cextra="$(for w_ in $(pwords "$cport" EXTRA_PATCHES); do pexp "$cport" "$w_" || exit 1; done)" || exit 2
for f in $pextra $cextra; do
    case "$f" in *:*) echo "ubuntu/manticore: an EXTRA_PATCHES with its -p is not taken here: $f" >&2; exit 2 ;; esac
    [ -f "$f" ] || { echo "ubuntu/manticore: no $f (EXTRA_PATCHES)" >&2; exit 2; }
done
# the dictionaries of the lemmatizers: textproc/manticore-lemmatizer (its DISTFILES, MASTER_SITES,
# distinfo, the sample of its section common), the package azsupport-manticore-lemmatizer
lport="$tree/textproc/manticore-lemmatizer"
[ -f "$lport/Makefile" ] && [ -f "$lport/distinfo" ] && [ -f "$lport/files/lemmatizer.conf.sample" ] ||
    { echo "ubuntu/manticore: no $lport (Makefile, distinfo, files/lemmatizer.conf.sample)" >&2; exit 2; }
lem_ver="$(pv "$lport" PORTVERSION | tr -d ' \t')"
lem_files="$(pwords "$lport" DISTFILES | tr '\n' ' ' | sed 's/ *$//')"
lem_site="$(pv "$lport" MASTER_SITES | tr -d ' \t')"
[ -n "$lem_ver" ] && [ -n "$lem_files" ] && [ -n "$lem_site" ] ||
    { echo "ubuntu/manticore: no PORTVERSION, DISTFILES or MASTER_SITES in $lport/Makefile" >&2; exit 2; }
[ -f "$pfiles/indexer.conf.sample" ] || { echo "ubuntu/manticore: no $pfiles/indexer.conf.sample" >&2; exit 2; }
# the files of this tree they are made of (the common makefiles they include), for the manifest
mfiles="$(mk_files "$port" | sed "s#^$tree/##" | tr '\n' ' ' | sed 's/ *$//')" &&
    cfiles="$(mk_files "$cport" | sed "s#^$tree/##" | tr '\n' ' ' | sed 's/ *$//')" || exit 2

rm -f "$res"/*.tail "$res/bins-bad.txt"
: > "$res/summary.txt"
cpu_model="$(sed -n 's/^model name[[:space:]]*: //p' /proc/cpuinfo | head -n 1)"
printf 'flags:    %s; %s\ncpu:      %s (%s cores)\nsystem:   %s\ncompiler: %s\n' "$cflags" "$ldhard" "${cpu_model:-?}" "$ncpu" \
    "$(. /etc/os-release && echo "$PRETTY_NAME"), $(uname -sr)" "$(gcc --version | head -n 1); $(cmake --version | head -n 1)" >> "$res/summary.txt"

# the versions of manticore.conf: those of this tree (deps.conf; zstd that of curl-deps.conf;
# rustc, cargo and rust-std that of lang/rust)
tree_ver() {
    case "$1" in
        zstd) awk '$1 == "zstd" { print $2; exit }' "$curl_deps" ;;
        rustc|cargo|rust-std) sed -n 's/^#.* Rust \([0-9]*\.[0-9]*\.[0-9]*\) .*/\1/p' "$rust_port" | head -n 1 ;;
        *) awk -v n="$1" '$1 == "upstream" && $2 == n { print $3; exit }' "$deps_conf" ;;
    esac
}
bad=""
for n in $(awk '!/^#/ && NF >= 5 { print $1 }' "$conf"); do
    tv="$(tree_ver "$n")"
    [ "$tv" = "$(src_ver "$n")" ] || bad="$bad $n (manticore.conf $(src_ver "$n"), this tree ${tv:-none})"
done
if [ -n "$bad" ]; then
    echo "versions FAIL  tools/ubuntu/manticore.conf is not at the versions of this tree:$bad" >> "$res/summary.txt"
    cat "$res/summary.txt"
    exit 1
fi

# This CPU has to run the code of the level (the checks after the build run it).
cpu_feats() {
    gcc "-march=$1" -dM -E - < /dev/null 2>/dev/null |
        sed -n -E 's/^#define __(SSE4_2|POPCNT|AVX|AVX2|BMI|BMI2|FMA|F16C|LZCNT|MOVBE)__ 1$/\1/p' | LC_ALL=C sort -u
}
cpu_feats "$cputype" > "$work/cpu-need"
cpu_feats native > "$work/cpu-have"
lacks="$(LC_ALL=C comm -23 "$work/cpu-need" "$work/cpu-have" | tr '\n' ' ' | sed 's/ *$//')"
if [ ! -s "$work/cpu-need" ] || [ -n "$lacks" ]; then
    printf 'cpu      FAIL  this CPU (%s) %s -march=%s\n' "${cpu_model:-?}" "${lacks:+lacks $lacks of}" "$cputype" >> "$res/summary.txt"
    cat "$res/summary.txt"
    exit 1
fi

# fetch_file <file> <sha256> <addresses>: a file into $dist, by its addresses in turn,
# three times; its SHA-256 checked
fetch_file() {
    f="$dist/$1"; want="$2"
    if [ -f "$f" ] && [ "$(sha256sum "$f" | cut -d ' ' -f 1)" = "$want" ]; then return 0; fi
    rm -f "$f"
    for try in 1 2 3; do
        for u in $(echo "$3" | tr ',' ' '); do
            if curl -fsSL --connect-timeout 30 --max-time 900 -o "$f.part" "$u"; then mv "$f.part" "$f"; break 2; fi
            echo "== ${f##*/}: $u failed (try $try of 3)"
            rm -f "$f.part"
        done
        [ "$try" = 3 ] || sleep $((try * 15))
    done
    [ -f "$f" ] || { echo "== ${f##*/}: no address gave it"; return 1; }
    h="$(sha256sum "$f" | cut -d ' ' -f 1)"
    [ "$h" = "$want" ] || { echo "== ${f##*/}: SHA-256 $h, not $want"; return 1; }
    echo "== ${f##*/}: $h"
}
# untar <file> <directory>: the release file into the directory (one directory on top in it)
untar() {
    mkdir -p "$2" || return 1
    case "$1" in
        *.tar.zst) zstd -dc "$dist/$1" | tar -xf - -C "$2" --strip-components=1 --no-same-owner ;;
        *) tar -xf "$dist/$1" -C "$2" --strip-components=1 --no-same-owner ;;
    esac
}
# gh_fetch <distinfo> <account> <project> <tag> <directory>: a GitHub archive of the port
# (its codeload address, its SHA-256 in the distinfo) into the directory
gh_fetch() {
    sh_="$(gh_sum "$1" "$2" "$3" "$4")"
    [ -n "$sh_" ] || { echo "== $2/$3 $4: not in ${1#"$tree/"}"; return 1; }
    fetch_file "$2-$3-$4_GH0.tar.gz" "$sh_" "https://codeload.github.com/$2/$3/tar.gz/$4" &&
        untar "$2-$3-$4_GH0.tar.gz" "$5"
}
# gh_tuples <distinfo> <source tree> <tuples>: each account:project:tag:group/subdir into
# <source tree>/<subdir>, in their order (limonp goes inside cppjieba)
gh_tuples() {
    d_="$1"; s_="$2"; shift 2
    for t_ in "$@"; do
        a_="${t_%%:*}"; r_="${t_#*:}"; p_="${r_%%:*}"; r_="${r_#*:}"; g_="${r_%%:*}"; sub_="${r_#*:}"; sub_="${sub_#*/}"
        echo "== $a_/$p_ $g_ -> $sub_"
        gh_fetch "$d_" "$a_" "$p_" "$g_" "$s_/$sub_" || return 1
    done
}
# port_patches <patch directory> <source tree> <EXTRA_PATCHES of the port> [<patches of Linux>...]:
# as the ports framework, the EXTRA_PATCHES first (one argument, the paths separated by blanks),
# then the patch-* of the PATCHDIR of the port (-p0), then those of
# tools/ubuntu/manticore/<line>-<tree>-*.patch (what the GCC of Linux needs and the clang of
# the port does not: a fix of upstream after the release, each with its origin on top)
port_patches() {
    pp_="$1"; ps_="$2"; px_="$3"; shift 3
    # shellcheck disable=SC2086
    for p_ in $px_ "$pp_"/patch-* "$@"; do
        [ -f "$p_" ] || continue
        echo "== ${p_#"$tree/"}"
        patch -F0 -p0 -N -s -d "$ps_" < "$p_" || { echo "== ${p_##*/} does not apply"; return 1; }
    done
}

# part <name> <command...>: one part, its log $res/<name>.log, a line in summary.txt
part() {
    n_="$1"; shift
    log_="$res/$n_.log"
    t0_=$(date +%s)
    say "$n_"
    ("$@") > "$log_" 2>&1
    rc_=$?
    if [ "$rc_" = 0 ]; then
        printf '%-12s OK    %5ss\n' "$n_" "$(( $(date +%s) - t0_ ))" >> "$res/summary.txt"
    else
        printf '%-12s FAIL  %5ss (%s.log)\n' "$n_" "$(( $(date +%s) - t0_ ))" "$n_" >> "$res/summary.txt"
        {
            tail -n 80 "$log_"
            echo "== disk: $(df -h "$work" | awk 'NR == 2 { print $4 " free of " $2 }')"
            echo "== errors in the log:"
            grep -n -E '\*\*\*|Error [0-9]+|No space|[Ee]rror:|undefined reference|CMake Error|FAILED:|error\[E' "$log_" | tail -n 25
        } > "$res/$n_.tail"
    fi
    say "$n_: $(tail -n 1 "$res/summary.txt" | awk '{ print $2 }')"
    return "$rc_"
}

# --- the parts ------------------------------------------------------------------------
# lib_src <name> [<dir>]: its release file of manticore.conf into $src/<name>, then
# files/deps/<name>-<version>.patch of azbsd/azbsd when there is one (-p0 in <dir> of the
# release: the source tree of its take line in deps.conf, source/ of ICU), as the FreeBSD
# builds and tools/ubuntu/build.sh apply it (ICU: the time zone data of tz 2026f; expat:
# CVE-2026-137992)
lib_src() {
    fetch_file "$(src_file "$1")" "$(src_sha "$1")" "$(src_urls "$1")" || return 1
    rm -rf "${src:?}/$1" && untar "$(src_file "$1")" "$src/$1" || return 1
    dp_="$tree/azbsd/azbsd/files/deps/$1-$(src_ver "$1").patch"
    [ -f "$dp_" ] || return 0
    echo "== ${dp_#"$tree/"}"
    patch -F0 -p0 -N -s -d "$src/$1/${2:-.}" < "$dp_" || { echo "== ${dp_##*/} does not apply"; return 1; }
}
# at <source> <configure arguments>: static and position independent, into $P
at() {
    s="$1"; shift
    (cd "$s" && CFLAGS="$cflags -fPIC" CXXFLAGS="$cflags -fPIC" ./configure --prefix="$P" --libdir="$P/lib" \
        --includedir="$P/include" --enable-static --disable-shared --with-pic "$@" && make -j"$ncpu" && make install)
}

# Rust: rustc, cargo and rust-std, installed into $R by their install.sh
b_rust() {
    rm -rf "$R" "$src/rust" && mkdir -p "$R" || return 1
    for c in rustc cargo rust-std; do
        lib_src "$c" && (cd "$src/$c" && bash install.sh --prefix="$R" --disable-ldconfig > /dev/null) || { echo "== $c: install.sh"; return 1; }
    done
    "$R/bin/rustc" --version && "$R/bin/cargo" --version || return 1
    v="$("$R/bin/rustc" --version | awk '{ print $2 }')"
    [ "$v" = "$(src_ver rustc)" ] || { echo "== rustc $v, not $(src_ver rustc)"; return 1; }
}
# zstd: the library only, static and position independent
b_zstd() {
    lib_src zstd || return 1
    make -C "$src/zstd/lib" -j"$ncpu" CFLAGS="$cflags -fPIC" PREFIX="$P" LIBDIR="$P/lib" INCLUDEDIR="$P/include" \
        install-static install-includes install-pc || return 1
    [ -f "$P/lib/libzstd.a" ] || { echo "== no $P/lib/libzstd.a"; return 1; }
}
b_expat() { lib_src expat && at "$src/expat" --without-docbook --without-examples --without-tests --without-xmlwf; }
# ICU: static, its data the file icudt<N>l.dat (--with-data-packaging=archive: libicudata
# a stub), which searchd finds in share/manticore/icu (u_setDataDirectory of src/icu.cpp)
b_icu() {
    lib_src icu source || return 1
    (cd "$src/icu/source" && CFLAGS="$cflags -fPIC" CXXFLAGS="$cflags -fPIC" ./configure --prefix="$P" \
        --libdir="$P/lib" --includedir="$P/include" --enable-static --disable-shared --with-data-packaging=archive \
        --disable-samples --disable-tests --disable-extras --disable-icuio --disable-layoutex --disable-dyload &&
        make -j"$ncpu" && make install) || return 1
    icudat="$(ls "$P"/share/icu/*/icudt*l.dat 2>/dev/null | head -n 1)"
    [ -n "$icudat" ] && [ -f "$P/lib/libicuuc.a" ] && [ -f "$P/lib/libicudata.a" ] ||
        { echo "== ICU: no libicuuc.a, libicudata.a or share/icu/*/icudt*l.dat in $P"; return 1; }
    echo "== ICU data: $icudat ($(du -k "$icudat" | cut -f 1) KB)"
}
# xxHash: its headers, and a CMake config of an interface target with them (Manticore
# includes it with XXH_INLINE_ALL: nothing to link), as the port writes it; the line 32 since
# 32.2.22 finds no config (cmake/GetxxHash.cmake takes the header of its pin by FetchContent):
# FETCHCONTENT_SOURCE_DIR_XXHASH of b_manticore gives it these headers, as textproc/manticore32
b_xxhash() {
    lib_src xxhash || return 1
    mkdir -p "$P/include" "$P/lib/cmake/xxHash" && cp "$src/xxhash/xxhash.h" "$src/xxhash/xxh3.h" "$P/include/" || return 1
    printf '%s\n' 'if (NOT TARGET xxHash::xxhash)' \
        '	add_library ( xxHash::xxhash INTERFACE IMPORTED )' \
        "	set_target_properties ( xxHash::xxhash PROPERTIES INTERFACE_INCLUDE_DIRECTORIES \"$P/include\" )" \
        'endif ()' > "$P/lib/cmake/xxHash/xxHashConfig.cmake"
}
b_oniguruma() {
    lib_src oniguruma && at "$src/oniguruma" || return 1
    [ -f "$P/lib/libonig.a" ] && [ -f "$P/lib/pkgconfig/oniguruma.pc" ] || { echo "== no libonig.a or oniguruma.pc in $P"; return 1; }
}

ms="$src/manticore"
mb="$work/build-manticore"
cs="$src/columnar"
cb="$work/build-columnar"
# Manticore: the sources of the port (its archive and GH_TUPLE), its patches, its post-patch
b_manticore_src() {
    rm -rf "$ms" "$mb" "$work/manticore-cache" || return 1
    gh_fetch "$pdistinfo" "$mc_acc" "$mc_proj" "$mc_ver" "$ms" || return 1
    # shellcheck disable=SC2086
    gh_tuples "$pdistinfo" "$ms" $mc_tuples || return 1
    port_patches "$ppatches" "$ms" "$pextra" "$here"/manticore/"$line"-manticore-*.patch || return 1
    # the post-patch of the port: the version in src/sphinxversion.h.in, galera from the
    # sources here, RE2 patched by the patch of Manticore (is_patched.txt: done)
    sed -i "s|^#define VERNUMBERS \"0\\.0\\.0\"\$|#define VERNUMBERS \"$mc_ver\"|" "$ms/src/sphinxversion.h.in" &&
        grep -q "^#define VERNUMBERS \"$mc_ver\"\$" "$ms/src/sphinxversion.h.in" ||
        { echo "== src/sphinxversion.h.in: no VERNUMBERS $mc_ver"; return 1; }
    cp "$pfiles/galera-local.cmake.in" "$ms/cmake/" &&
        patch -F0 -s -d "$ms/freebsd-deps/re2" -p1 < "$ms/libre2/libre2.patch" &&
        cp "$ms/libre2/CMakeLists.txt" "$ms/freebsd-deps/re2/CMakeLists.txt" &&
        echo ok > "$ms/freebsd-deps/re2/is_patched.txt"
}
# the cmake options of the port, with the libraries of $P, the paths of Linux and no
# distribution of upstream (DISTR: not "debian", which /etc/debian_version would choose: its
# layout is that of the packages of Manticore)
b_manticore() {
    d="$ms/freebsd-deps"
    # the API of columnar: COLUMNAR_LOCATOR (the line 14: the sources of the port), or the
    # submodule mcl with MC_COLUMNAR_ARGS (the line 32)
    if [ -n "$mc_locator" ]; then
        [ -d "$d/$mc_locator" ] || { echo "== no $d/$mc_locator (COLUMNAR_LOCATOR)"; return 1; }
        export COLUMNAR_LOCATOR="SOURCE_DIR $d/$mc_locator"
    else
        unset COLUMNAR_LOCATOR
        [ -f "$ms/mcl/CMakeLists.txt" ] || { echo "== no COLUMNAR_LOCATOR and no $ms/mcl/CMakeLists.txt (the submodule mcl)"; return 1; }
    fi
    # the programs export their symbols (CMAKE_ENABLE_EXPORTS of upstream, for the plugins):
    # not those of the libraries of $P, which would stand in for the libraries of the system
    # that a library loaded with them takes (the zstd of the libcrypto of Debian 13 and of
    # libcurl, run 47435411300)
    # shellcheck disable=SC2086
    LDFLAGS="$ldhard -Wl,--exclude-libs=libzstd.a:libexpat.a:libicuuc.a:libicudata.a" \
    CMAKE_POLICY_VERSION_MINIMUM=3.5 \
    cmake -S "$ms" -B "$mb" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$F" -DDISTR=azsupport \
        -DBUILD_TESTING=OFF \
        -DCMAKE_INSTALL_LOCALSTATEDIR=/var/lib/manticore \
        -DCMAKE_INSTALL_RUNSTATEDIR=/run \
        -DCACHEB="$work/manticore-cache" \
        -DWITH_GALERA=ON -DGALERA_SOURCE_DIR="$d/galera" -DWSREP_SOURCE_DIR="$d/wsrep" \
        -DWITH_RE2=ON -DWITH_RE2_FORCE_STATIC=ON \
        -DWITH_STEMMER=ON -DWITH_STEMMER_FORCE_STATIC=ON \
        -DWITH_ICU=ON -DWITH_ICU_FORCE_STATIC=OFF -DICU_ROOT="$P" \
        -DICU_INCLUDE_DIR="$P/include" -DICU_UC_LIBRARY_RELEASE="$P/lib/libicuuc.a" \
        -DCMAKE_CXX_STANDARD_LIBRARIES="$P/lib/libicudata.a" \
        -DWITH_JIEBA=ON \
        -DWITH_SSL=ON -DOPENSSL_USE_STATIC_LIBS=OFF \
        -DWITH_ZLIB=ON \
        -DWITH_ZSTD=ON -DDL_ZSTD=OFF -DZSTD_LINK_LIBRARIES="$P/lib/libzstd.a" -DZSTD_INCLUDE_DIRS="$P/include" \
        -DWITH_CURL=ON -DCURL_NO_CURL_CMAKE=ON \
        -DWITH_EXPAT=ON -DDL_EXPAT=OFF -DEXPAT_LIBRARY="$P/lib/libexpat.a" -DEXPAT_INCLUDE_DIR="$P/include" \
        -DWITH_ICONV=ON -DWITH_MYSQL=ON \
        -DWITH_ODBC=OFF -DWITH_POSTGRESQL=OFF \
        -DCMAKE_PREFIX_PATH="$P" \
        -DFETCHCONTENT_FULLY_DISCONNECTED=ON \
        -DFETCHCONTENT_SOURCE_DIR_CCTZ="$d/cctz" \
        -DFETCHCONTENT_SOURCE_DIR_JIEBA="$d/cppjieba" \
        -DFETCHCONTENT_SOURCE_DIR_NLOHMANN_JSON="$d/nljson" \
        -DFETCHCONTENT_SOURCE_DIR_RE2="$d/re2" \
        -DFETCHCONTENT_SOURCE_DIR_ROARING="$d/roaring" \
        -DFETCHCONTENT_SOURCE_DIR_STEMMER="$d/stemmer" \
        -DFETCHCONTENT_SOURCE_DIR_UNI-ALGO="$d/uni-algo" \
        -DFETCHCONTENT_SOURCE_DIR_XXHASH="$P/include" \
        $mc_col_args || return 1
    # what cmake found: zstd and expat linked (not loaded), libcurl and MySQL loaded, the
    # runtime of mcl not built (the line 32); into the summary
    grep -E '^(DL_[A-Z]+|[A-Z]+_LIB|WITH_[A-Z_]+|MCL_LOCAL_RUNTIME|ICU_UC_LIBRARY_RELEASE|ZSTD_LINK_LIBRARIES|EXPAT_LIBRARY|Boost_DIR|OPENSSL_SSL_LIBRARY):' "$mb/CMakeCache.txt" |
        sort | tee "$res/manticore-cmake.txt"
    CMAKE_POLICY_VERSION_MINIMUM=3.5 cmake --build "$mb" -j "$ncpu" || return 1
    DESTDIR="$stage" cmake --install "$mb" --strip
}
# columnar: the sources of the port, its patches and post-patch (the version), the
# embeddings by cargo (BUILD_EMBEDDINGS_LOCALLY; Oniguruma of $P, opt-level 3 as the port:
# at configure time in the line 14, at build time in the line 32), the builds of MC_BUILDS:
# plain (the level), _avx2 (and _avx512 in the line 32); DESTDIR for the install only (the
# builds with AVX install themselves into their build directories)
b_columnar_src() {
    rm -rf "$cs" "$cb" "$work/columnar-cache" || return 1
    gh_fetch "$cdistinfo" "$col_acc" "$col_proj" "$col_tag" "$cs" || return 1
    # shellcheck disable=SC2086
    gh_tuples "$cdistinfo" "$cs" $col_tuples || return 1
    port_patches "$cpatches" "$cs" "$cextra" "$here"/manticore/"$line"-columnar-*.patch || return 1
    sed -i "s|^project ( columnar VERSION 0\\.0\\.0 )|project ( columnar VERSION ${col_ver%%-*} )|" "$cs/CMakeLists.txt" &&
        grep -q "^project ( columnar VERSION ${col_ver%%-*} )" "$cs/CMakeLists.txt" ||
        { echo "== columnar: no project VERSION ${col_ver%%-*} in CMakeLists.txt"; return 1; }
}
b_columnar() {
    d="$cs/freebsd-deps"
    mkdir -p "$work/cargo-home" || return 1
    # cargo runs at configure time (14) or at build time (32): its environment for both
    export PATH="$R/bin:$PATH" CARGO_HOME="$work/cargo-home" CARGO_PROFILE_RELEASE_OPT_LEVEL=3 CARGO_TERM_COLOR=never \
        RUSTFLAGS="-C target-cpu=$cputype" RUSTONIG_SYSTEM_LIBONIG=1 RUSTONIG_STATIC_LIBONIG=1 \
        PKG_CONFIG_PATH="$P/lib/pkgconfig" CACHEB="$work/columnar-cache" CMAKE_POLICY_VERSION_MINIMUM=3.5
    # the MKL of Intel: the embeddings of the line 32 take it (the cargo feature mkl) where
    # MKLROOT or /opt/intel/oneapi/mkl has it (cmake/GetMKL.cmake); the port has none
    unset MKLROOT
    if [ -f "$cs/cmake/GetMKL.cmake" ] && [ -e /opt/intel/oneapi/mkl ]; then
        echo "== /opt/intel/oneapi/mkl on this machine: the embeddings would link the MKL of Intel, which the port has not"
        return 1
    fi
    # shellcheck disable=SC2086
    cmake -S "$cs" -B "$cb" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$F" \
        -DBUILD_TESTING=OFF -DBUILD_EMBEDDINGS_LOCALLY=ON \
        -DFETCHCONTENT_FULLY_DISCONNECTED=ON \
        -DFETCHCONTENT_SOURCE_DIR_FASTPFOR="$d/fastpfor" \
        -DFETCHCONTENT_SOURCE_DIR_HNSWLIB="$d/hnswlib" \
        -DFETCHCONTENT_SOURCE_DIR_PGM="$d/pgm" \
        -DFETCHCONTENT_SOURCE_DIR_STREAMVBYTE="$d/streamvbyte" \
        $col_cmake_args || return 1
    cmake --build "$cb" -j "$ncpu" || return 1
    DESTDIR="$stage" cmake --install "$cb" || return 1
    # the crates in the embeddings and their licences (cargo metadata of Cargo.lock, those of
    # this platform: the build downloaded them)
    PATH="$R/bin:$PATH" CARGO_HOME="$work/cargo-home" cargo metadata --manifest-path "$cs/embeddings/Cargo.toml" \
        --format-version 1 --locked --filter-platform x86_64-unknown-linux-gnu > "$work/crates.json" || return 1
    python3 -I -c 'import json, sys
m = json.load(open(sys.argv[1]))
for p in sorted(m["packages"], key=lambda p: (p["name"], p["version"])):
    print("%s %s: %s%s" % (p["name"], p["version"], p.get("license") or "?", "" if p.get("source") else " (the embeddings of columnar)"))' "$work/crates.json" > "$work/crates.txt" || return 1
    echo "== crates: $(wc -l < "$work/crates.txt")"
}

# What upstream installs for Debian alone and the port puts in post-install: the config as
# the sample (the paths of Linux), the module of galera, the dictionaries of cppjieba, the
# data of ICU, tzdata a link to /usr/share/zoneinfo, the manual pages; nothing in /var or /run
b_stage() {
    rm -rf "${stage:?}/var" "$stage/run" "$stage$F/etc/manticoresearch" || return 1
    d="$stage$F/share/manticore"
    mkdir -p "$stage$F/etc" "$d/modules" "$d/jieba" "$d/icu" "$stage$F/share/man/man1" || return 1
    # the sample of the port, with the paths of Linux; the line of aZsupport.com after its head
    # where the port has none
    sed -e 's|/var/db/manticore|/var/lib/manticore|g' -e 's|/var/run/manticore|/run/manticore|g' \
        "$pfiles/manticore.conf.sample" |
        awk -v cr="$copyright" -v have="$(grep -c 'aZsupport\.com' "$pfiles/manticore.conf.sample")" \
            'have == 0 && !d && !/^#/ { print cr; d = 1 } { print }' > "$stage$F/etc/manticore.conf.sample" || return 1
    grep -q 'aZsupport\.com, https://azsupport\.com' "$stage$F/etc/manticore.conf.sample" ||
        { echo "== manticore.conf.sample: no line of aZsupport.com"; return 1; }
    grep -q -e '/var/db/' -e '/var/run/' "$stage$F/etc/manticore.conf.sample" &&
        { echo "== manticore.conf.sample: a path of FreeBSD left: $(grep -e '/var/db/' -e '/var/run/' "$stage$F/etc/manticore.conf.sample")"; return 1; }
    # the section indexer: manticore.d/indexer.conf.sample of the port (postinst makes indexer.conf of it
    # when no section indexer is in the config, as pkg-post-install of the port)
    mkdir -p "$stage$F/etc/manticore.d" && install -m 644 "$pfiles/indexer.conf.sample" "$stage$F/etc/manticore.d/indexer.conf.sample" || return 1
    c="$work/manticore-cache/$(uname -s | tr 'A-Z' 'a-z')-$(uname -m)"
    g="$(ls "$c"/galera/lib/libgalera_manticore.so* 2>/dev/null | head -n 1)"
    [ -n "$g" ] || { echo "== no $c/galera/lib/libgalera_manticore.so"; return 1; }
    install -m 755 "$g" "$d/modules/libgalera_manticore.so" && strip --strip-unneeded "$d/modules/libgalera_manticore.so" || return 1
    ls "$c"/jieba/dict/*.utf8 > /dev/null 2>&1 || { echo "== no $c/jieba/dict/*.utf8"; return 1; }
    install -m 644 "$c"/jieba/dict/*.utf8 "$d/jieba/" || return 1
    icudat="$(ls "$P"/share/icu/*/icudt*l.dat 2>/dev/null | head -n 1)"
    [ -n "$icudat" ] && install -m 644 "$icudat" "$d/icu/" || { echo "== no $P/share/icu/*/icudt*l.dat"; return 1; }
    ln -sfn /usr/share/zoneinfo "$d/tzdata" || return 1
    for m in searchd indexer indextool; do
        gzip -9nc "$ms/doc/$m.1" > "$stage$F/share/man/man1/$m.1.gz" || return 1
    done
    for f in "$d"/modules/lib_manticore_*.so; do strip --strip-unneeded "$f" || return 1; done
    # the licences: the program's, and those of the libraries in it (each its own directory)
    L="$stage$F/share/licenses"
    mkdir -p "$L/manticore$line" "$L/manticore$line-columnar" || return 1
    cp "$ms/LICENSE" "$L/manticore$line/LICENSE" && cp -R "$ms/component-licenses" "$L/manticore$line/component-licenses" &&
        for f in LICENSE NOTICE LICENSE-binary NOTICE-binary; do cp "$cs/$f" "$L/manticore$line-columnar/$f" || return 1; done &&
        cp -R "$cs/licenses-binary" "$L/manticore$line-columnar/licenses-binary" &&
        cp "$work/crates.txt" "$L/manticore$line-columnar/crates.txt" || return 1
    lic galera "$ms/freebsd-deps/galera" && lic wsrep-API "$ms/freebsd-deps/wsrep" &&
        lic re2 "$ms/freebsd-deps/re2" && lic snowball "$ms/freebsd-deps/stemmer" && lic cctz "$ms/freebsd-deps/cctz" &&
        lic CRoaring "$ms/freebsd-deps/roaring" && lic uni-algo "$ms/freebsd-deps/uni-algo" &&
        lic nlohmann-json "$ms/freebsd-deps/nljson" && lic cppjieba "$ms/freebsd-deps/cppjieba" &&
        lic limonp "$ms/freebsd-deps/cppjieba/deps/limonp" && lic icu "$src/icu" && lic xxhash "$src/xxhash" &&
        lic zstd "$src/zstd" && lic expat "$src/expat" && lic oniguruma "$src/oniguruma" &&
        lic FastPFor "$cs/freebsd-deps/fastpfor" && lic streamvbyte "$cs/freebsd-deps/streamvbyte" &&
        lic PGM-index "$cs/freebsd-deps/pgm" && lic hnswlib "$cs/freebsd-deps/hnswlib" || return 1
    # Boost: the copyright of its -dev package (the Boost Software License)
    b="$(ls -d /usr/share/doc/libboost-context1.*-dev 2>/dev/null | head -n 1)"
    [ -n "$b" ] && [ -f "$b/copyright" ] || { echo "== no /usr/share/doc/libboost-context1.*-dev/copyright"; return 1; }
    mkdir -p "$stage$F/share/licenses/azsupport-$rel/boost" && cp "$b/copyright" "$stage$F/share/licenses/azsupport-$rel/boost/copyright"
}
# the dictionaries of the lemmatizers (textproc/manticore-lemmatizer): its archives by the distinfo of the
# port, their .pak into share/manticore, the sample of the section common beside them (postinst of the
# package makes etc/manticore.d/lemmatizer.conf of it, as pkg-post-install of the port); their licences
# (LICENSE of the port) into share/licenses/manticore-lemmatizer, with the text of LGPL-2.1 of the system
# (/usr/share/common-licenses of base-files), as the package of the port has them in share/licenses
b_lemmatizer() {
    d_="$stage$F/share/manticore"
    rm -rf "$work/lemmatizer" && mkdir -p "$work/lemmatizer" "$d_" || return 1
    for f_ in $lem_files; do
        sh_="$(awk -v f="$f_" '/^SHA256 \(/ { n = $2; sub(/^\(/, "", n); sub(/\)$/, "", n); sub(/.*\//, "", n); if (n == f) { print $4; exit } }' "$lport/distinfo")"
        [ -n "$sh_" ] || { echo "== $f_: not in the distinfo of textproc/manticore-lemmatizer"; return 1; }
        fetch_file "$f_" "$sh_" "$lem_site$f_" && tar -xzf "$dist/$f_" -C "$work/lemmatizer" --no-same-owner || return 1
    done
    for l_ in $(echo "$lem_files" | tr ' ' '\n' | sed 's/\..*//'); do
        [ -f "$work/lemmatizer/$l_.pak" ] || { echo "== no $l_.pak in $l_ of $lem_files"; return 1; }
        install -m 644 "$work/lemmatizer/$l_.pak" "$d_/$l_.pak" && echo "== $l_.pak: $(sha256sum "$d_/$l_.pak" | cut -d ' ' -f 1)" || return 1
    done
    install -m 644 "$lport/files/lemmatizer.conf.sample" "$d_/lemmatizer.conf.sample" || return 1
    ld_="$stage$F/share/licenses/manticore-lemmatizer"
    [ -f /usr/share/common-licenses/LGPL-2.1 ] || { echo "== no /usr/share/common-licenses/LGPL-2.1"; return 1; }
    mkdir -p "$ld_" && install -m 644 /usr/share/common-licenses/LGPL-2.1 "$ld_/LGPL-2.1" || return 1
    {
        echo "The dictionaries of the lemmatizers of Manticore Search ($lem_site):"
        echo "de.pak, en.pak, ru.pak - the AOT dictionaries of Alexey Sokirko and others"
        echo "(https://github.com/sokirko74/aot): LGPL-2.1; uk.pak: LGPL-2.1-or-later."
        echo "The text of the licence: LGPL-2.1 beside this file."
    } > "$ld_/LICENSE" && chmod 644 "$ld_/LICENSE"
}
# lic <library> <source tree>: its licence files into share/licenses/azsupport-<rel>/<library>
# (tools/ubuntu/manticore-deb.sh puts them into the doc of the package that has it)
lic() {
    dl_="$stage$F/share/licenses/azsupport-$rel/$1"
    mkdir -p "$dl_" || return 1
    for f_ in "$2"/LICENSE* "$2"/LICENCE* "$2"/COPYING* "$2"/COPYRIGHT* "$2"/NOTICE* "$2"/PATENTS* "$2"/license*; do
        [ -f "$f_" ] && cp "$f_" "$dl_/"
    done
    [ -n "$(ls -A "$dl_")" ] || { echo "== $1: no licence file in ${2#"$work/"}"; return 1; }
}

# --- the checks of the files -----------------------------------------------------------
# The programs and the modules: PIE (the programs), RELRO, BIND_NOW, no run path, and nothing
# linked but the libraries of the system named above
ok_libs="linux-vdso.so.1 ld-linux-x86-64.so.2 libc.so.6 libm.so.6 libmvec.so.1 libpthread.so.0 libdl.so.2 librt.so.1 libstdc++.so.6 libgcc_s.so.1 libz.so.1 libssl.so.3 libcrypto.so.3"
check_elf() {
    f="$1"; kind="$2"
    [ -f "$f" ] || { echo "${f#"$stage"}: missing" >> "$res/bins-bad.txt"; return; }
    type="$(readelf -h "$f" | awk '/Type:/ { print $2 }')"
    relro="$(readelf -l "$f" | grep -c GNU_RELRO)"
    now="$(readelf -d "$f" | grep -c -E 'BIND_NOW|FLAGS_1.*NOW')"
    rp="$(readelf -d "$f" | sed -n 's/.*(R[UN]*PATH).*\[\(.*\)\].*/\1/p')"
    need="$(readelf -d "$f" | sed -n 's/.*(NEEDED).*\[\(.*\)\].*/\1/p' | tr '\n' ' ' | sed 's/ *$//')"
    printf '%s: %s KB, ELF type %s, RELRO %s, BIND_NOW %s, run path %s; NEEDED: %s\n' "${f#"$stage"}" \
        "$(du -k "$f" | cut -f 1)" "$type" "$relro" "$now" "${rp:-none}" "$need" >> "$res/bins.txt"
    for l in $need; do
        case " $ok_libs " in *" $l "*) ;; *) echo "${f#"$stage"}: NEEDED $l, not a library of the system named in manticore.sh" >> "$res/bins-bad.txt" ;; esac
    done
    [ "$kind" != program ] || [ "$type" = DYN ] || echo "${f#"$stage"}: not a PIE (ELF type $type)" >> "$res/bins-bad.txt"
    [ "$relro" -gt 0 ] || echo "${f#"$stage"}: no RELRO" >> "$res/bins-bad.txt"
    [ "$now" -gt 0 ] || echo "${f#"$stage"}: no BIND_NOW" >> "$res/bins-bad.txt"
    [ -z "$rp" ] || echo "${f#"$stage"}: a run path ($rp)" >> "$res/bins-bad.txt"
}
progs="searchd indexer indextool spelldump wordbreaker index_converter"
check_bins() {
    : > "$res/bins.txt"
    for b in $progs; do check_elf "$stage$F/bin/$b" program; done
    for m in "$stage$F"/share/manticore/modules/*.so; do check_elf "$m" module; done
    # the modules: galera, the embeddings, and columnar, secondary and knn of each build of
    # MC_BUILDS (plain, _avx2; _avx512 in the line 32), no other
    mods="libgalera_manticore lib_manticore_knn_embeddings"
    for l in columnar secondary knn; do
        for b in $col_builds; do mods="$mods lib_manticore_$l${b#plain}"; done
    done
    for m in $mods; do
        [ -f "$stage$F/share/manticore/modules/$m.so" ] || echo "share/manticore/modules/$m.so: missing" >> "$res/bins-bad.txt"
    done
    for m in "$stage$F"/share/manticore/modules/*.so; do
        n="${m##*/}"
        case " $mods " in *" ${n%.so} "*) ;; *) echo "share/manticore/modules/$n: not a build of MC_BUILDS ($col_builds)" >> "$res/bins-bad.txt" ;; esac
    done
    # no instruction of AVX-512 in the builds plain and _avx2 of columnar, secondary and knn
    # (textproc/manticore32-columnar/files/avx512-count.awk, for both lines): searchd loads _avx2
    # on a CPU with AVX2 and without AVX-512 (or without its VPOPCNTDQ), where one stops it with
    # SIGILL (the _avx2 of 32.2.19 and 32.2.22 took streamvbyte or FastPFOR of _avx512 now and
    # then: files/patch-cmake_update__bundle.cmake there); the embeddings (Rust) choose their
    # code by the CPU at run time
    for m in "$stage$F"/share/manticore/modules/lib_manticore_*.so; do
        n="${m##*/}"
        case "$n" in *_avx512.so|lib_manticore_knn_embeddings.so) continue ;; esac
        # shellcheck disable=SC2046
        set -- $(objdump -d --insn-width=16 "$m" | awk -f "$tree/textproc/manticore32-columnar/files/avx512-count.awk")
        echo "$n: instructions of AVX-512: ${1:-?} of ${2:-?}" >> "$res/bins.txt"
        [ "${1:-x}" = 0 ] && [ "${2:-0}" -gt 0 ] ||
            echo "share/manticore/modules/$n: ${1:-?} instructions of AVX-512 of ${2:-?}, in a build for CPUs without it" >> "$res/bins-bad.txt"
    done
    # the libraries of $P inside the programs, not exported by them (--exclude-libs)
    for b in searchd indexer; do
        x="$(readelf --dyn-syms -W "$stage$F/bin/$b" | awk '$7 != "UND" { print $8 }' |
            grep -E '^(ZSTD_|ZDICT_|XML_|u_[A-Za-z_]+_[0-9]+$|ucol_|ubrk_|icudt)' | head -n 5 | tr '\n' ' ')"
        [ -z "$x" ] || echo "$b exports symbols of zstd, expat or ICU: $x" >> "$res/bins-bad.txt"
    done
    # what searchd says of itself and of the libraries of columnar (they run on this CPU:
    # the check above; the builds with AVX where it has it)
    MANTICORE_MODULES="$stage$F/share/manticore/modules" "$stage$F/bin/searchd" --version > "$res/searchd-version.txt" 2>&1 ||
        echo "searchd --version failed: $(head -n 3 "$res/searchd-version.txt" | tr '\n' ' ')" >> "$res/bins-bad.txt"
    v="$(head -n 1 "$res/searchd-version.txt")"
    echo "searchd --version: $v" >> "$res/bins.txt"
    # the builds it took (glibc names what it loads): _avx512 on a CPU with AVX-512F and
    # AVX512-VPOPCNTDQ where MC_BUILDS has it, else _avx2 on a CPU with AVX2, else plain
    ld="$(MANTICORE_MODULES="$stage$F/share/manticore/modules" LD_DEBUG=files "$stage$F/bin/searchd" --version 2>&1 > /dev/null |
        sed -n 's|.*file=.*/\(lib_manticore_[a-z0-9_]*\.so\) .*dynamically loaded.*|\1|p' | LC_ALL=C sort -u | tr '\n' ' ' | sed 's/ *$//')"
    cpu=" $(grep -m 1 '^flags' /proc/cpuinfo | sed 's/^flags[[:space:]]*:[[:space:]]*//') "
    want=""
    case " $col_builds :$cpu" in *" _avx512 "*:*" avx512f "*) case "$cpu" in *" avx512_vpopcntdq "*) want=_avx512 ;; esac ;; esac
    if [ -z "$want" ]; then case " $col_builds :$cpu" in *" _avx2 "*:*" avx2 "*) want=_avx2 ;; esac; fi
    echo "searchd --version loads: ${ld:-nothing} (this CPU:$(for x in avx2 avx512f avx512_vpopcntdq; do case "$cpu" in *" $x "*) printf ' %s' "$x" ;; esac; done))" >> "$res/bins.txt"
    for k in columnar secondary knn; do
        case " $ld " in *" lib_manticore_$k$want.so "*) ;; *) echo "searchd --version on this CPU: no lib_manticore_$k$want.so loaded ($ld)" >> "$res/bins-bad.txt" ;; esac
    done
    case "$v" in
        *[!0-9.]0.0.0[!0-9.]*) echo "searchd --version: a version 0.0.0: $v" >> "$res/bins-bad.txt" ;;
        "Manticore $mc_ver "*"(columnar ${col_ver%%-*} "*"(secondary ${col_ver%%-*} "*"(knn ${col_ver%%-*} "*"(embeddings "*) ;;
        *) echo "searchd --version: not Manticore $mc_ver with columnar, secondary, knn ${col_ver%%-*} and embeddings: $v" >> "$res/bins-bad.txt" ;;
    esac
    # their versions: indexer --version, indextool -v
    for b in "indexer --version" "indextool -v"; do
        n="${b%% *}"
        # shellcheck disable=SC2086
        MANTICORE_MODULES="$stage$F/share/manticore/modules" "$stage$F/bin/"$b > "$res/$n-version.txt" 2>&1
        echo "$b: $(head -n 1 "$res/$n-version.txt")" >> "$res/bins.txt"
        grep -q "^Manticore $mc_ver " "$res/$n-version.txt" || echo "$b: not Manticore $mc_ver: $(head -n 1 "$res/$n-version.txt")" >> "$res/bins-bad.txt"
    done
}

manifest() {
    {
        echo "Manticore Search $mc_ver and Manticore Columnar $col_ver of azsupport/ports for $os_name (amd64, $cputype),"
        echo "built $(date -u '+%Y-%m-%d %H:%M UTC') on $(. /etc/os-release && echo "$PRETTY_NAME"), $(gcc --version | head -n 1), $(cmake --version | head -n 1)"
        echo "commit: $(git -C "$tree" rev-parse HEAD 2>/dev/null || echo '?') of https://github.com/azsupport/ports (tools/ubuntu/manticore.sh)"
        echo "CFLAGS and CXXFLAGS: $cflags; LDFLAGS: $ldhard; Rust: $("$R/bin/rustc" --version), -C target-cpu=$cputype, opt-level 3"
        echo "searchd --version: $(head -n 1 "$res/searchd-version.txt")"
        echo
        echo "Sources: the ports textproc/manticore$line and textproc/manticore$line-columnar (their distinfo; the makefiles $mfiles $cfiles):"
        printf '  %s/%s %s\n' "$mc_acc" "$mc_proj" "$mc_ver" "$col_acc" "$col_proj" "$col_tag"
        for t in $mc_tuples $col_tuples; do
            a="${t%%:*}"; r="${t#*:}"; p="${r%%:*}"; r="${r#*:}"; echo "  $a/$p ${r%%:*}"
        done
        echo "and tools/ubuntu/manticore.conf (static in the programs, the versions of azsupport; Rust for the build):"
        awk '!/^#/ && NF >= 5 { printf "  %-12s %-8s %s sha256 %s\n", $1, $2, $3, $4 }' "$conf"
        echo "The crates of the embeddings (Cargo.lock): $(wc -l < "$work/crates.txt"), in share/licenses/manticore$line-columnar/crates.txt"
        echo
        echo "Patches (those of the ports, then those of Linux, then those of azbsd/azbsd/files/deps to the libraries of"
        echo "manticore.conf, -p0):"
        for p in "$ppatches"/patch-* "$cpatches"/patch-* "$here"/manticore/"$line"-*.patch; do
            [ -f "$p" ] && echo "  ${p#"$tree/"}: $(grep -v -m 1 'aZsupport\.com' "$p" | cut -c 1-140)"
        done
        for n in $(awk '!/^#/ && NF >= 5 { print $1 }' "$conf"); do
            p="$tree/azbsd/azbsd/files/deps/$n-$(src_ver "$n").patch"
            [ -f "$p" ] && echo "  ${p#"$tree/"}: $(grep -v -m 1 'aZsupport\.com' "$p" | cut -c 1-140)"
        done
        echo "  and the post-patch of the ports: VERNUMBERS $mc_ver, columnar VERSION ${col_ver%%-*}, RE2 with libre2.patch of Manticore"
        for p in $pextra $cextra; do
            echo "  and EXTRA_PATCHES ${p#"$tree/"}, applied first: $(grep -v -m 1 'aZsupport\.com' "$p" | cut -c 1-140)"
        done
        echo "The API of columnar in Manticore: ${mc_locator:+the sources of the port (COLUMNAR_LOCATOR, freebsd-deps/$mc_locator)}${mc_col_args:+its submodule mcl ($mc_col_args)};"
        echo "the columnar libraries: the builds $col_builds${col_cmake_args:+, $col_cmake_args}"
        echo
        echo "Of the system: $ok_libs; Boost $(sed -n 's/^Boost_DIR:PATH=.*Boost-\([0-9.]*\).*/\1/p' "$mb/CMakeCache.txt") (static, in the build);"
        echo "loaded when used: $(sed -n 's/^CURL_LIB:FILEPATH=//p' "$mb/CMakeCache.txt") (Buddy), $(sed -n 's/^MYSQL_LIB:FILEPATH=//p' "$mb/CMakeCache.txt") (the MySQL sources of indexer)"
        echo
        echo "The dictionaries of the lemmatizers (azsupport-manticore-lemmatizer): textproc/manticore-lemmatizer $lem_ver,"
        echo "$lem_files of $lem_site (the SHA-256 of its distinfo): AOT de, en, ru LGPL-2.1, uk LGPL-2.1-or-later"
        echo
        echo "Licences: Manticore Search GPL-3.0-or-later (share/licenses/manticore$line), Manticore Columnar"
        echo "Apache-2.0 (share/licenses/manticore$line-columnar), galera GPL-2.0 and the other libraries in"
        echo "/usr/local/share/doc/<package>/licenses/."
    } > "$res/VERSIONS"
}

rm -rf "$stage" "$P"
mkdir -p "$stage" "$P" || exit 1
rc=0
for p in rust zstd expat icu xxhash oniguruma manticore_src manticore columnar_src columnar stage lemmatizer; do
    if ! part "$p" "b_$p"; then rc=1; break; fi
done
[ ! -s "$res/manticore-cmake.txt" ] || sed 's/^/cmake:    /' "$res/manticore-cmake.txt" >> "$res/summary.txt"
if [ "$rc" = 0 ]; then
    # the checks first: VERSIONS has the searchd --version of them
    check_bins
    manifest
    if [ -s "$res/bins-bad.txt" ]; then
        rc=1
    elif AZSUPPORT_COLUMNAR_CMAKE_ARGS="$col_cmake_args" AZSUPPORT_LEMMATIZER_VERSION="$lem_ver" sh "$here/manticore-deb.sh" "$stage" "$cputype" "$out" "$res" \
            "$sys" "$line" "$mc_ver" "$col_ver" "$mb/CMakeCache.txt" > "$res/deb.log" 2>&1; then
        sed -n -e 's/^== /deb: /p' -e 's/^ Depends: /     Depends: /p' -e 's/^ Recommends: /     Recommends: /p' "$res/debs.txt" >> "$res/summary.txt"
    else
        rc=1
        echo "deb      FAIL  tools/ubuntu/manticore-deb.sh (deb.log)" >> "$res/summary.txt"
        tail -n 40 "$res/deb.log" > "$res/deb.tail"
    fi
fi
echo "== $res/summary.txt"
cat "$res/summary.txt" "$res/bins.txt" 2>/dev/null
for f in "$res"/*.tail "$res/bins-bad.txt"; do
    [ -s "$f" ] || continue
    echo "== $f"
    cat "$f"
done
exit "$rc"
