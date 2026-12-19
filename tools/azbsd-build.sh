#!/bin/sh
# azbsd-build.sh - build the libraries of azbsd from the FreeBSD ports listed in
# azbsd/azbsd/files/deps.conf, as the kinds of their lib lines say, each kind by ports
# of its own (aZ, 26.11.2026):
# --static: every library of the kind static, static and position independent, into
# the static tree /usr/local/azbsd/static (lib/, include/, bin/), in one build: the
# port azbsd/azbsd (the package azbsd), for PHP built on a server; frozen since
# 14.12.2026 (aZ 12:42: «пока замораживаем проект», the menu of the fork that builds PHP
# on a server): its port is out of the builds (azbsd/azbsd/Makefile.frozen), this mode stays;
# --lib <name>: one library of the kind shared, the port of the official origin of its
# library with the official name of its package (aZ, 14.12.2026 12:40: «заменяем
# официальные пакеты на свои и расковыриваем azbsd либ порт на порты свои»; until then
# azbsd/<name>, the package azbsd-<name>, in the shared tree /usr/local/azbsd with its run
# path): built for AZBSD_PREFIX, the PREFIX of its port (/usr/local: lib/*.so with their
# SONAME and no run path, found by the hints of ldconfig as the official ones, include/,
# libdata/pkgconfig/, the *-config scripts) and installed with DESTDIR into the stage of its
# port, against the packages of the libraries of its needs line in deps.conf, for the
# packages: PHP and its modules, Apache and the modules it loads, and the programs (curl,
# FFmpeg, ImageMagick, GraphicsMagick, mc, ...), and the official ports of this tree that
# depend on its origin: one copy of every library for all of them (aZ, 10.11.2026: our ports
# link each other's shared libraries). A shared build takes the patched source of the port of
# its library, the options of the static one, the other libraries of its needs line (their
# packages) and what it takes of the ports of this tree (ports_so): the OpenSSL of
# security/openssl (OPENSSLBASE; aZ, 12.12.2026 18:32: everything of ours that needs SSL on
# it, not on the base) and the libzstd of archivers/zstd (aZ 20:04: brotli and zstd ports of
# their own); nothing of the static tree (its archives, which the linker would take as they
# are or leave for a .so of the same name) is seen by it. The static
# tree takes the OpenSSL of security/openssl too (aZ, 12.12.2026 23:23: «линкуй весь ссл
# на наш порт openssl, а не на базу»): its include/openssl, lib/libssl.so and
# lib/libcrypto.so are links to those of the port, its openssl.pc, libssl.pc and
# libcrypto.pc name them (ssl_static). PHP built against the static tree on a server
# (tools/azsupport-ports.sh of azsupport/php-src: php, php-fpm, php-cgi, libphp.so)
# needs no library of /usr/local/lib but libssl.so.17 and libcrypto.so.17 of the
# package openssl (a run dependency of the package azbsd): a pkg upgrade or
# packages of another FreeBSD version cannot break it, and in Apache the copies of the
# libraries in PHP do not mix with those of other modules (their symbols stay
# hidden). Moved from tools/build-deps.sh of https://github.com/azsupport/php-src
# (08.11.2026).
#
# Usage (FreeBSD, as root; the ports run it in their post-fetch and do-build, see the
# heads of azbsd/azbsd/Makefile.frozen and azbsd/azbsd/Makefile.lib):
#   sh tools/azbsd-build.sh --static [<name>...]
#                         the static tree: every library of the kind static (into an
#                         empty AZBSD_STATIC), or only these again (the rest must
#                         be there); the port azbsd/azbsd (frozen)
#   sh tools/azbsd-build.sh --lib <name>
#                         the shared library <name> for AZBSD_PREFIX, where the
#                         packages of the libraries it needs are installed, installed
#                         with DESTDIR into the stage AZBSD_STAGEDIR; the port of the
#                         origin of its lib line, which gives its lines of the confs and
#                         its files (AZBSD_LIB_CONF, AZBSD_LIB_FILES: conf_lines_of)
#   sh tools/azbsd-build.sh --fetch [<name>...]
#                         fetch the distfiles of the official ports of these libraries
#                         (default: those of the kind static) into AZBSD_DISTDIR
#                         (make fetch of each; the post-fetch of the ports)
#   sh tools/azbsd-build.sh --tools
#                         install the build tools (pkg)
# Without one of them: this usage, exit 2.
#
# For every library the ports framework fetches the distfiles of the port at the
# commit of deps.conf, checks them against its distinfo, extracts them and
# applies the port's patches (make patch, in the official tree PORTSDIR, which
# has to be at that commit); this script then configures and builds
# the source tree that way with its own options. A "take" line of deps.conf (a
# new upstream release the port does not have yet) gives the release file
# instead: taken from AZBSD_TAKE_DISTFILES (the distfiles of the port that
# builds it), else fetched here, checked against the SHA-256 of the line, handed to
# the framework with a distinfo of its own, with the port's patches or those of
# files/deps/<name>-<version>/. curl and the libraries it needs
# ("bundle" in deps.conf) are the ones of --with-curl=bundled instead: the
# release files of files/curl.conf and files/curl-deps.conf
# (tools/azbsd-curl-sources.sh), built by files/curl/build-libcurl.sh for the
# static tree, with only what PHP needs (curl itself static only: the libcurl.a of
# PHP built on a server), and by their s_<name> for the shared one; the curl program
# and libcurl.so.4 of the package curl, the libcurl of every package (aZ,
# 10.11.2026), are a build of their own, with the options of the port ftp/curl,
# against the shared libraries (the port ftp/curl and its build script, curl-build.sh).
# The static libraries: -fPIC, into AZBSD_STATIC (default /usr/local/azbsd/static),
# their licences into AZBSD_STATIC/LICENSES/, their manifests (see interfaces) into
# AZBSD_STATIC/share/azbsd/interface/, their VERSIONS into share/doc/azbsd/VERSIONS of
# the directory above it (the path the fork reads). The static tree is the place those
# libraries have on the servers (their .pc files and *-config scripts name it): --static
# installs into it, on a build machine, a jail or a chroot of its own, and does not start
# while a package has files there, or files are there that are neither of a package nor
# of an unfinished build of this script (/usr/local/azbsd/.az-build marks one, which is
# then removed). The shared library of --lib: configured for AZBSD_PREFIX (default
# /usr/local, the PREFIX of its port: its .pc files and *-config scripts name it),
# installed with DESTDIR into the stage AZBSD_STAGEDIR (default AZBSD_WORK/stage), never
# into AZBSD_PREFIX of the build machine, where the packages of the libraries of its needs
# line are; in the stage what its build installed less what our packages leave out
# (archives, programs, manual pages, documents: finish_so), its .pc files in
# libdata/pkgconfig (as fixup-lib-pkgconfig of the framework), its licences
# (share/licenses/<package>/<name>-*, AZBSD_LIB_PKGBASE), its manifest
# (share/azbsd/interface/<name>.txt) and its VERSIONS (share/azbsd/versions/<name>.txt);
# its port copies the stage into its own. --lib does not start while its own manifest is
# installed (its package). The work in AZBSD_WORK/deps (default
# /var/tmp/azbsd-work/deps). Results go to AZBSD_RESULTS (default azbsd-results/ of the
# current directory: summary.txt with the status of the builds of every library, one log
# per library, shared.txt and shared-bad.txt of the checks of the shared library, see
# finish_so; VERSIONS); the summary is printed at the end.
#
# Compiler flags as on the servers: CPUTYPE and CFLAGS of /etc/make.conf (such as
# CPUTYPE?=x86-64-v3 and CFLAGS=-O3 -pipe) with the protections of tools/make.conf.in
# (-fstack-protector-strong, -fstack-clash-protection, -D_FORTIFY_SOURCE=2) and
# -fno-strict-aliasing, and -fPIC. AZBSD_CPUTYPE and AZBSD_CFLAGS win over make.conf
# (MAKE_CONF, default /etc/make.conf);
# without either: x86-64-v3 and -O3 -pipe. The build runs what it compiles
# (configure tests, the data tools of ICU), so it stops at once on a CPU that
# cannot run code of that level; PHP built against the bundle needs it too.
#
# Exit status: 0 everything built, 1 a library failed (the others are still
# built where they can be) or this CPU cannot run the level, 2 usage,
# AZBSD_STATIC is not free for the build, the library of --lib is installed, or the lines of the confs and the files
# the port of --lib gives are not those of deps.conf (azbsd-lib-ports.sh, next to
# this script, makes the ports from it).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
# A build as from a shell. The make of the port that runs this script leaves its
# MAKEFLAGS in the environment: its command line and the variables the framework
# hands to sub-makes (.MAKEFLAGS of bsd.port.mk: ARCH=amd64, OPSYS, OSVERSION, ...),
# which every gmake here would take as variables of its own command line, above
# those of the Makefiles: FFmpeg's ARCH=x86 became ARCH=amd64, so no x86 object
# was built (ld: undefined symbol ff_bwdif_init_x86 ..., 08.11.2026).
unset MAKEFLAGS MFLAGS MAKELEVEL __MKLVL__
tools="$(cd "$(dirname "$0")" && pwd)"
# the confs and patches: files/ of the port azbsd/azbsd
files="${AZBSD_FILESDIR:-$tools/../azbsd/azbsd/files}"
conf="$files/deps.conf"
# P: the static tree (AZBSD_STATIC), where the static libraries are on the servers, and A,
# the directory above it (its share/doc/azbsd/VERSIONS and the mark of a build); S: the
# prefix of the shared library of --lib (AZBSD_PREFIX, the PREFIX of its port), where the
# packages of the libraries it needs are (see the head comment)
P="${AZBSD_STATIC:-/usr/local/azbsd/static}"
P="${P%/}"
case "$P" in /?*/static) ;; *) echo "azbsd-build: AZBSD_STATIC $P: not a directory static/ under one of its own" >&2; exit 2 ;; esac
A="${P%/static}"
S="${AZBSD_PREFIX:-/usr/local}"
S="${S%/}"
work="${AZBSD_WORK:-/var/tmp/azbsd-work}/deps"
# the OpenSSL of the shared libraries (USES=ssl of their ports: security/openssl,
# /usr/local) and the place of the ports of this tree (archivers/zstd)
O="${OPENSSLBASE:-/usr/local}"
L="${LOCALBASE:-/usr/local}"
res="${AZBSD_RESULTS:-$(pwd)/azbsd-results}"
# the stage of --lib: the DESTDIR of its install, its files under S as on the servers
# (R; its port copies the stage into its STAGEDIR)
stage="${AZBSD_STAGEDIR:-${AZBSD_WORK:-/var/tmp/azbsd-work}/stage}"
stage="${stage%/}"
R="$stage$S"
# the official tree at the commit of deps.conf
ports="${PORTSDIR:-/usr/ports}"
# the distfiles of the ports (their make fetch, make patch) and those of the take lines
distdir="${AZBSD_DISTDIR:-$work/distfiles}"
takedist="${AZBSD_TAKE_DISTFILES:-$(pwd)/distfiles}"
ncpu="$(sysctl -n hw.ncpu 2>/dev/null || echo 2)"
major="$(uname -r | cut -d. -f1)"

usage() {
    printf '%s\n' \
        'usage: sh tools/azbsd-build.sh --static [<name>...]   the static tree (the port azbsd/azbsd, frozen)' \
        '       sh tools/azbsd-build.sh --lib <name>           one shared library (the port of its origin)' \
        '       sh tools/azbsd-build.sh --fetch [<name>...]    the distfiles of their official ports' \
        '       sh tools/azbsd-build.sh --tools                the build tools (pkg)' >&2
}
# the mode: static, lib (its library in $lib) or fetch
mode="" lib=""
case "${1:-}" in
    --tools)
        # Build tools only; none of their libraries is linked into the bundle (the
        # compiler does not search /usr/local, pkg-config only the bundle and base).
        pkgs="git cmake ninja meson python3 gmake nasm perl5 pkgconf lzip bison autoconf automake libtool gettext-tools m4 gperf tcl86"
        # shellcheck disable=SC2086
        env ASSUME_ALWAYS_YES=yes pkg install -y $pkgs
        rc=$?
        for t in $pkgs; do pkg info -e "$t" || echo "azbsd-build: package $t is not installed"; done
        exit $rc ;;
    --static) mode=static; shift ;;
    --lib)
        [ $# -eq 2 ] && [ -n "$2" ] || { usage; exit 2; }
        mode=lib lib="$2"; shift 2 ;;
    --fetch) mode=fetch; shift ;;
    *) usage; exit 2 ;;
esac
[ -f "$conf" ] || { echo "azbsd-build: no $conf (AZBSD_FILESDIR: files/ of the port azbsd/azbsd)" >&2; exit 2; }
# the stage is a directory of its own (the files of the library and its licences go there)
case "$stage" in ""|/) echo "azbsd-build: AZBSD_STAGEDIR is /: no stage of its own" >&2; exit 2 ;; esac
# the licences: of the static tree, or of the library in the stage, in the directory of
# share/licenses of its package (AZBSD_LIB_PKGBASE, the name of the package of its port)
if [ "$mode" = lib ]; then licd="$R/share/licenses/${AZBSD_LIB_PKGBASE:-$lib}"; else licd="$P/LICENSES"; fi

say() { printf '[azbsd-build %s] %s\n' "$(date '+%H:%M:%S')" "$*"; }

# A variable of make.conf (VAR=, ?=, := and += lines; comments dropped), as in
# tools/config-check.sh.
mk_conf="${MAKE_CONF:-/etc/make.conf}"
mc_get() {
    [ -r "$mk_conf" ] || return 0
    awk -v v="$1" '
        { sub(/#.*/, "") }
        $0 ~ "^[ \t]*" v "[ \t]*[?:]?=" { s = $0; sub("^[ \t]*" v "[ \t]*[?:]?=[ \t]*", "", s); val = s; have = 1; next }
        $0 ~ "^[ \t]*" v "[ \t]*\\+=" { s = $0; sub("^[ \t]*" v "[ \t]*\\+=[ \t]*", "", s); val = val " " s; have = 1 }
        END { if (have) { sub(/[ \t]+$/, "", val); print val } }
    ' "$mk_conf"
}

# The flags of every library: CPUTYPE and CFLAGS of the servers (see above), the
# two protections, position independent so that they can go into libphp.so, and
# nothing from /usr/local: the base compiler does not search it, pkg-config only
# sees the bundle and the base system. A -march in CFLAGS gives way to CPUTYPE.
cputype="${AZBSD_CPUTYPE:-$(mc_get CPUTYPE)}"
cputype="${cputype:-x86-64-v3}"
opt="${AZBSD_CFLAGS:-$(mc_get CFLAGS)}"
# shellcheck disable=SC2086
opt="$(printf '%s\n' ${opt:--O3 -pipe} | grep -v -e '^-march=' -e '^-fPIC$' | tr '\n' ' ' | sed 's/ *$//')"
level="${cputype#x86-64-}"
# the compiler of the port (Mk/bsd.overlay.mk: clang of devel/llvm<N>, AZBSD_TOOLCHAIN_ENV),
# the cc of the base system without it
export CC="${AZBSD_CC:-cc}" CXX="${AZBSD_CXX:-c++}"
export CFLAGS="$opt -march=$cputype -fstack-protector-strong -fstack-clash-protection -fno-delete-null-pointer-checks -Wformat -Wformat-security -D_FORTIFY_SOURCE=2 -fno-strict-aliasing -fPIC"
export CXXFLAGS="$CFLAGS"
export CPPFLAGS="-I$P/include"
export LDFLAGS="-L$P/lib"
# pkg-config with --static: there are only static libraries, so link tests and
# tools need the libraries behind them too (libidn2: libiconv).
mkdir -p "$work/bin"
printf '%s\n' '#!/bin/sh' 'exec pkgconf --static "$@"' > "$work/bin/pkg-config-static"
chmod +x "$work/bin/pkg-config-static"
export PKG_CONFIG="$work/bin/pkg-config-static"
export PKG_CONFIG_LIBDIR="$P/lib/pkgconfig:$P/libdata/pkgconfig:/usr/libdata/pkgconfig"
unset PKG_CONFIG_PATH
# the PATH without the static tree, for the shared builds (so_env)
path0="$PATH"
# The shared libraries built with GCC of the packages instead of clang (that of the port:
# clang of devel/llvm<N>, AZBSD_CC of Mk/bsd.overlay.mk): those that lib-bench.sh
# found at least 2% faster with it, the whole interval of about 95% below zero (aZ,
# 09.11.2026; lib-bench run 42619158312: expat -12.6%, lcms2 -6.7%, sqlite3 -3.7%), and
# xxhash, which prog-bench measured (aZ, 17.11.2026; prog-bench run
# 44048576099, xxhsum -b: XXH3_64b -30.3%, XXH128 -31.2%, XXH32 -0.8%, XXH64 0; the
# checksums of rsync are XXH3 and XXH128); since 27.11.2026 the C libraries it builds
# clearly faster than clang 23 and the base clang 19 (aZ 08:43: «окей, следуем инфе с
# тестов»; lib-bench3.sh of 26.11.2026, the geometric mean of the benchmarks of each against
# clang 23, GCC 16 the clear winner of its run): libffi -16.9%, c-ares -13.8%, libiconv
# -10.7%, libyaml -10.4%, libmaxminddb -7.8%, libxml2 -5.4%, tidy -4.1%, libmcrypt -2.9%,
# libidn2 -2.8% (docs/compiler-choice/decision.md of azsupport/azsupport); and those of pictures
# without OpenMP and C++ (aZ 10:07: «да»): freetype2 -2.5%, webp -2.1% (lcms2 since
# 09.11.2026; cairo and fribidi are ports: USES=azgcc). Not the C++ ones (icu, libheif,
# libde265, libmemcached, fmt: libstdc++ of GCC beside the libc++ of clang in one process),
# not zstd, lz4 and oniguruma (cc_base below).
# Their static builds (b_*, for PHP built on a server) stay with clang: not measured.
# GCC as lib-bench measured it and as the PHP ports have it (Mk/Uses/azgcc.mk):
# -std=gnu17 (the C of clang 19; GCC 15 and later default to C23),
# -fno-semantic-interposition (with -fPIC GCC would not inline or bind the calls of
# a library to its own exported functions), -static-libgcc in CC (libgcc linked into
# each library: no NEEDED libgcc_s.so.1; in CC because libtool passes no
# -static-libgcc of LDFLAGS to the link of a shared library). AZBSD_GCC_SO="": none.
gcc_so="${AZBSD_GCC_SO-sqlite3 expat lcms2 xxhash libffi c-ares libiconv libyaml libmaxminddb libxml2 tidy libmcrypt libidn2 freetype2 webp}"
gcc_bin="${AZBSD_GCC_BIN:-gcc16}"
gcc_env() {
    g="$(command -v "$gcc_bin")" || { echo "== $1: no $gcc_bin (lang/${gcc_bin}, a BUILD_DEPENDS of the port of $1)"; return 1; }
    export CC="$g -static-libgcc"
    export CFLAGS="$CFLAGS -std=gnu17 -fno-semantic-interposition"
    echo "== $1: shared build with $("$g" --version | head -n 1) (lib-bench: >= 2% faster than clang), CC=$CC, CFLAGS=$CFLAGS"
}
# The libraries built with the cc of the base system, the clang 19 of FreeBSD 15.1, the
# static and the shared one, whatever the compiler of the port (AZBSD_CC of
# Mk/bsd.overlay.mk: clang of devel/llvm<N>): zstd and lz4, which it builds faster than
# clang 23 (aZ, 27.11.2026 08:43: «окей, следуем инфе с тестов»; the decompression of zstd
# 10-14% and of lz4 2-3% slower with clang 23 and GCC 16, prog-bench run 45894859965; the
# compression of zstd and lz4 within the spread; docs/compiler-choice/decision.md of
# azsupport/azsupport), and oniguruma (aZ 10:07: «да»; lib-bench3.sh of 26.11.2026: clang 23
# +5.9% and GCC 16 +2.0% to clang 19, the clear winner in every run). Its tools by their
# paths: cc in the PATH of the port is clang of devel/llvm<N> (BINARY_ALIAS of
# Mk/bsd.overlay.mk). No LTO in their builds: the bitcode of LLVM 19 in an archive the lld of
# LLVM 23 would read, the converse not.
# AZBSD_CC_BASE="": none. A library in both lists stops the build.
cc_base="${AZBSD_CC_BASE-zstd lz4 oniguruma}"
base_env() {
    export CC=/usr/bin/cc CXX=/usr/bin/c++ AR=/usr/bin/ar NM=/usr/bin/nm RANLIB=/usr/bin/ranlib
    echo "== $1: $2 build with the cc of the base system ($(/usr/bin/cc --version 2>&1 | head -n 1)), CC=$CC, AR=$AR"
}
for n in $cc_base; do
    case " $gcc_so " in *" $n "*) echo "azbsd-build: $n is in both AZBSD_GCC_SO and AZBSD_CC_BASE" >&2; exit 2 ;; esac
done
export PATH="$P/bin:$PATH"
# LTO (x264, as its port) puts LLVM bitcode into static archives: their index
# needs the ar of LLVM, taken by name when ar of the base system is another one.
unset AR RANLIB NM
if [ -n "${AZBSD_AR:-}" ]; then
    # those of the LLVM of the compiler (AZBSD_TOOLCHAIN_ENV): the ar of LLVM 19 of the
    # base system does not read the bitcode of a newer LLVM
    export AR="$AZBSD_AR" RANLIB="${AZBSD_RANLIB:-ranlib}" NM="${AZBSD_NM:-nm}"
elif ! ar --version 2>/dev/null | grep -q LLVM && command -v llvm-ar >/dev/null 2>&1; then
    export AR=llvm-ar RANLIB=llvm-ranlib NM=llvm-nm
fi

ports_commit="$(awk '$1 == "ports" { print $2 }' "$conf")"
libs_all="$(awk '$1 == "lib" { print $2 }' "$conf")"
port_of() { awk -v n="$1" '$1 == "lib" && $2 == n { print $3 }' "$conf"; }
# has_kind <name> <static|shared>: the kinds of its lib line name it
has_kind() { awk -v n="$1" -v k="$2" '$1 == "lib" && $2 == n { m = split($4, t, ","); for (i = 1; i <= m; i++) if (t[i] == k) f = 1 } END { exit !f }' "$conf"; }
# take_of <name>: "version release-file SHA-256 source-dir" of its take line, if any
take_of() { awk -v n="$1" '$1 == "take" && $2 == n { print $3, $4, $5, $6 }' "$conf"; }
# libs_of_kind <static|shared>: the libraries of that kind, in the order of deps.conf
libs_of_kind() { for _l in $libs_all; do if has_kind "$_l" "$1"; then echo "$_l"; fi; done; }
# needs_of <name>: the libraries of its needs line (none without one)
needs_of() { awk -v n="$1" '$1 == "needs" && $2 == n { for (i = 3; i <= NF; i++) print $i }' "$conf"; }
# needs_closure <name>: those, the libraries they need, and so on, each once
needs_closure() {
    _todo="$(needs_of "$1")" _seen=""
    while :; do
        # shellcheck disable=SC2086
        set -- $_todo
        [ $# -gt 0 ] || break
        _x="$1"; shift; _todo="$*"
        case " $_seen " in *" $_x "*) continue ;; esac
        _seen="$_seen $_x"
        _todo="$_todo $(needs_of "$_x" | tr '\n' ' ')"
    done
    echo "${_seen# }"
}
# conf_lines_of <name>: the lines of a library in the confs, its lib, take and needs
# lines of deps.conf and, for a library of the bundled curl, its line of
# curl-deps.conf, in this order, each with
# its fields one space apart, joined by "; ": AZBSD_LIB_CONF of its port (the origin
# of its lib line), which has them so in its hash. lib_files_of <name>: the files of
# files/ (relative to it) its build reads besides the confs, sorted, one space apart:
# deps/<name>-*.patch and deps/<name>-<version> of its take line (when there is that
# directory; a port of FreeBSD), curl/<name>-<version>.patch and, for libssh2 (its
# ssh2_algos), curl/build-libcurl.sh (a library of the bundled curl):
# AZBSD_LIB_FILES of the port, which takes them into its hash. --lib checks both
# against what the port gives; azbsd-lib-ports.sh, next to this script, writes the
# ports with the same.
conf_lines_of() {
    {
        for _k in lib take needs; do
            awk -v k="$_k" -v n="$1" '$1 == k && $2 == n { $1 = $1; print }' "$conf"
        done
        if [ "$(port_of "$1")" = bundle ]; then
            awk -v n="$1" '!/^#/ && NF >= 7 && $1 == n { $1 = $1; print }' "$files/curl-deps.conf"
        fi
    } | awk '{ printf "%s%s", (NR > 1 ? "; " : ""), $0 } END { if (NR > 0) printf "\n" }'
}
lib_files_of() {
    {
        if [ "$(port_of "$1")" = bundle ]; then
            _v="$(awk -v n="$1" '!/^#/ && NF >= 7 && $1 == n { print $2 }' "$files/curl-deps.conf")"
            if [ -n "$_v" ] && [ -f "$files/curl/$1-$_v.patch" ]; then echo "curl/$1-$_v.patch"; fi
            if [ "$1" = libssh2 ]; then echo curl/build-libcurl.sh; fi
        else
            for _f in "$files/deps/$1"-*.patch; do
                if [ -f "$_f" ]; then echo "deps/${_f##*/}"; fi
            done
            _v="$(take_of "$1" | awk '{ print $1 }')"
            if [ -n "$_v" ] && [ -d "$files/deps/$1-$_v" ]; then echo "deps/$1-$_v"; fi
        fi
    } | LC_ALL=C sort | tr '\n' ' ' | sed 's/ $//'
}

# The official tree PORTSDIR has to be at the commit of deps.conf (the builder
# checks it out there; a tree that is not a git checkout is taken for it, with a
# warning). It is only read here, never changed.
ports_check() {
    [ -f "$ports/Mk/bsd.port.mk" ] || { echo "azbsd-build: no ports tree in $ports (PORTSDIR)" >&2; return 1; }
    h="$(git -C "$ports" rev-parse HEAD 2>/dev/null)"
    if [ -z "$h" ]; then
        echo "azbsd-build: $ports is not a git checkout: taken for freebsd-ports $ports_commit of deps.conf" >&2
        return 0
    fi
    [ "$h" = "$ports_commit" ] && return 0
    echo "azbsd-build: $ports is at $h, deps.conf has $ports_commit: build with the tree at that commit, or change the ports line of deps.conf" >&2
    return 1
}
# JPEG_PORT as in make.conf of the servers: the ports with USES=jpeg (gd, ImageMagick) take mozjpeg.
# A make of its own, as from a shell: nothing of the make of the port that runs this
# script (MAKEFLAGS: its command line, its job server) reaches the official ports.
pmake() {
    p="$1"; shift
    env -u MAKEFLAGS -u MFLAGS -u __MKLVL__ make -C "$ports/$p" BATCH=yes NO_DEPENDS=yes \
        DISABLE_VULNERABILITIES=yes JPEG_PORT=graphics/mozjpeg \
        PORTSDIR="$ports" WRKDIRPREFIX="$work/wrk" DISTDIR="$distdir" "$@"
}

# Builds: $1 is the source tree after the ports' patches.
# For GNU configure the ports framework puts its own config.guess and config.sub
# into the tree (old ones do not know FreeBSD 15); so does this.
fix_guess() {
    find "$1" \( -name config.guess -o -name config.sub \) -type f | while IFS= read -r f; do
        cp "$ports/Templates/${f##*/}" "$f" && chmod a+rx "$f"
    done
}
at() {
    src="$1"; shift
    fix_guess "$src"
    (cd "$src" && ./configure --prefix="$P" --libdir="$P/lib" --includedir="$P/include" \
        --enable-static --disable-shared --with-pic "$@" && gmake -j"$ncpu" && gmake install)
}
cm() {
    src="$1"; shift
    cmake -S "$src" -B "$src/_az" -G Ninja -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$P" -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_PREFIX_PATH="$P" \
        -DCMAKE_IGNORE_PREFIX_PATH=/usr/local -DBUILD_SHARED_LIBS=OFF \
        -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DCMAKE_C_FLAGS="$CFLAGS" -DCMAKE_CXX_FLAGS="$CXXFLAGS" "$@" &&
        cmake --build "$src/_az" -j "$ncpu" && cmake --install "$src/_az"
}
# meson as USES=meson of the ports (release, the optimization of CFLAGS), static
# and position independent
ms() {
    src="$1"; shift
    (cd "$src" && meson setup _az --prefix="$P" --libdir=lib --buildtype=release -Doptimization=plain \
        --default-library=static -Db_staticpic=true --wrap-mode=nodownload "$@" &&
        ninja -C _az -j "$ncpu" && ninja -C _az install)
}

b_libiconv() {
    # one job, as the port (MAKE_JOBS_UNSAFE); am_cv_func_iconv=no, as the port: not the iconv of libc
    fix_guess "$1"
    (cd "$1" && ./configure --prefix="$P" --libdir="$P/lib" --enable-static --disable-shared --with-pic \
        --disable-nls --enable-extra-encodings am_cv_func_iconv=no && gmake && gmake install)
}
b_lz4() {
    (cd "$1/lib" && gmake -j"$ncpu" liblz4.a liblz4.pc PREFIX="$P" LIBDIR="$P/lib" BUILD_SHARED=no &&
        gmake install PREFIX="$P" LIBDIR="$P/lib" PKGCONFIGDIR="$P/lib/pkgconfig" BUILD_SHARED=no)
}
b_libxml2() { at "$1" --sysconfdir="$P/share" --without-python --with-iconv="$P" --with-zlib --without-icu --without-lzma --without-readline --without-history --with-http; }
b_icu() { at "$1" --with-data-packaging=static --disable-layoutex --disable-tests --disable-samples --disable-extras; }
b_oniguruma() { cm "$1" -DBUILD_TEST=OFF -DENABLE_POSIX_API=ON; }
b_libzip() {
    cm "$1" -DENABLE_OPENSSL=ON -DENABLE_GNUTLS=OFF -DENABLE_MBEDTLS=OFF -DENABLE_COMMONCRYPTO=OFF \
        -DENABLE_WINDOWS_CRYPTO=OFF -DENABLE_BZIP2=ON -DENABLE_LZMA=OFF -DENABLE_ZSTD=ON \
        -DBUILD_TOOLS=OFF -DBUILD_REGRESS=OFF -DBUILD_OSSFUZZ=OFF -DBUILD_EXAMPLES=OFF -DBUILD_DOC=OFF \
        -DOPENSSL_ROOT_DIR="$P" || return 1
    # the OpenSSL of the tree (ssl_static) by its name in libzip.pc, not by the path of its link
    for pc in "$P/lib/pkgconfig/libzip.pc" "$P/libdata/pkgconfig/libzip.pc"; do
        [ -f "$pc" ] && sed -i '' -E -e "s#$P/lib/lib(ssl|crypto)\.so#-l\1#g" "$pc"
    done
    return 0
}
b_png() { cm "$1" -DPNG_SHARED=OFF -DPNG_STATIC=ON -DPNG_TESTS=OFF -DPNG_TOOLS=OFF -DPNG_DEBUG_POSTFIX=""; }
b_mozjpeg() {
    # as the port (JPEG8 API, SIMD), without the tools' PNG input and TurboJPEG, which gd does not use.
    # Absolute install directories: the GNUInstallDirs of mozjpeg takes a relative one as relative to
    # the current directory, so that CMAKE_INSTALL_LIBDIR=lib of cm put libjpeg.a, libjpeg.pc and its
    # cmake files outside the bundle (only the headers and manual pages got in).
    cm "$1" -DENABLE_SHARED=OFF -DENABLE_STATIC=ON -DWITH_JPEG8=ON -DWITH_SIMD=ON -DREQUIRE_SIMD=OFF \
        -DWITH_ARITH_DEC=OFF -DWITH_ARITH_ENC=OFF -DWITH_12BIT=OFF -DWITH_JAVA=OFF -DWITH_JPEG7=OFF \
        -DWITH_TURBOJPEG=OFF -DPNG_SUPPORTED=OFF -DWITH_MEM_SRCDST=ON -DFORCE_INLINE=ON \
        -DCMAKE_INSTALL_LIBDIR="$P/lib" -DCMAKE_INSTALL_INCLUDEDIR="$P/include" \
        -DCMAKE_INSTALL_BINDIR="$P/bin" -DCMAKE_INSTALL_MANDIR="$P/share/man" \
        -DCMAKE_INSTALL_DOCDIR="$P/share/doc/mozjpeg"
}
b_webp() {
    at "$1" --enable-libwebpdecoder --enable-libwebpdemux --enable-libwebpmux --disable-gl --disable-sdl \
        --disable-png --disable-jpeg --disable-tiff --disable-gif --disable-wic
}
b_freetype2() {
    cm "$1" -DFT_REQUIRE_ZLIB=ON -DFT_DISABLE_BZIP2=OFF -DFT_DISABLE_PNG=ON -DFT_DISABLE_HARFBUZZ=ON \
        -DFT_DISABLE_BROTLI=ON
}
# gd: the port runs autoreconf (USES=autoreconf); without fontconfig, X, TIFF, AVIF,
# HEIF. LIQ (the palette of imagegif() and imagetruecolortopalette() of PHP; aZ,
# 11.11.2026) with libimagequant of the port graphics/libimagequant, the one library
# of a port of this tree in azbsd, linked, not built here (it is Rust): in the static
# tree its archive and header as links to those of the port and an imagequant.pc of
# its own with the libraries its Rust code needs (the Libs.private of the .pc of the
# port; LIBS for the test of configure), which gdlib.pc requires; for the shared
# build a directory of the work with its header and libimagequant.so (libgd.so takes
# libimagequant.so.0.* of /usr/local/lib, one of ldconfig, by its SONAME)
b_gd() {
    lq=/usr/local/libdata/pkgconfig/imagequant.pc
    for f in /usr/local/include/libimagequant.h /usr/local/lib/libimagequant.a "$lq"; do
        [ -e "$f" ] || { echo "== no $f (the package libimagequant of graphics/libimagequant)"; return 1; }
    done
    ll="$(pkgconf --static --libs-only-l --libs-only-other "$lq" | tr ' ' '\n' | grep -v -x -e -limagequant -e '' | tr '\n' ' ')"
    mkdir -p "$P/include" "$P/lib/pkgconfig" &&
        ln -sf /usr/local/include/libimagequant.h "$P/include/libimagequant.h" &&
        ln -sf /usr/local/lib/libimagequant.a "$P/lib/libimagequant.a" &&
        printf '%s\n' "prefix=$P" 'libdir=${prefix}/lib' 'includedir=${prefix}/include' '' 'Name: imagequant' \
            'Description: libimagequant of graphics/libimagequant' "Version: $(pkgconf --modversion "$lq")" \
            'Libs: -L${libdir} -limagequant' "Libs.private: $ll" 'Cflags: -I${includedir}' \
            > "$P/lib/pkgconfig/imagequant.pc" || return 1
    (cd "$1" && autoreconf -fi) &&
        (LIBS="$ll" && export LIBS &&
            at "$1" --enable-gd-formats --with-zlib --with-png="$P" --with-jpeg="$P" --with-webp="$P" \
                --with-freetype="$P" --without-fontconfig --without-xpm --without-x --without-tiff \
                --without-avif --without-heif --without-raqm --with-liq="$P" --with-libiconv-prefix="$P") &&
        grep -q '^#define HAVE_LIBIMAGEQUANT 1' "$1/src/config.h" ||
        { echo "== gd: configure found no libimagequant (src/config.h)"; return 1; }
    pc_add "$P/lib/pkgconfig/gdlib.pc" Requires.private imagequant
}
# libmcrypt: C of 2007, what GCC 14 and later and clang 16 and later refuse (implicit int and
# declarations, int-conversion, incompatible pointer types) warnings, as the base clang 19
# has them (lib-bench3.sh built it so with the three)
mcrypt_cflags="-Wno-error=implicit-function-declaration -Wno-error=implicit-int -Wno-error=int-conversion -Wno-error=incompatible-pointer-types"
b_libmcrypt() { (CFLAGS="$CFLAGS $mcrypt_cflags"; export CFLAGS; at "$1"); }
b_libevent() { at "$1" --enable-openssl --enable-thread-support --disable-samples --disable-libevent-regress; }
b_libmemcached() {
    # no SASL (cyrus-sasl loads its mechanisms as modules); the hashes of the port
    cm "$1" -DENABLE_SASL=OFF -DBUILD_TESTING=OFF -DBUILD_DOCS=OFF -DBUILD_DOCSONLY=OFF \
        -DENABLE_HASH_FNV64=ON -DENABLE_HASH_HSIEH=ON -DENABLE_HASH_MURMUR=ON -DENABLE_MEMASLAP=OFF
}
b_libsodium() { at "$1"; }
# argon2_nodebug <source>: the CFLAGS of the Makefile of argon2 without its -g (no debug
# in our builds, aZ 17.11.2026; its -O3 stays, -march by OPTTARGET)
argon2_nodebug() {
    sed 's/^\(CFLAGS += -std=c89 -O3 -Wall\) -g /\1 /' "$1/Makefile" > "$1/Makefile.az" &&
        mv -f "$1/Makefile.az" "$1/Makefile" &&
        ! grep -q '^CFLAGS +=.* -g ' "$1/Makefile" || { echo "== argon2: -g still in its Makefile"; return 1; }
}
b_argon2() {
    # its Makefile builds static and shared, with -march=$(OPTTARGET) (native by default)
    argon2_nodebug "$1" &&
    (cd "$1" && gmake -j"$ncpu" libargon2.a OPTTARGET="$cputype" &&
        mkdir -p "$P/include" "$P/lib/pkgconfig" && cp include/argon2.h "$P/include/" &&
        cp libargon2.a "$P/lib/" &&
        printf '%s\n' "prefix=$P" 'libdir=${prefix}/lib' 'includedir=${prefix}/include' '' \
            'Name: libargon2' 'Description: Argon2 password hashing' 'Version: 20190702' \
            'Libs: -L${libdir} -largon2 -lpthread' 'Cflags: -I${includedir}' > "$P/lib/pkgconfig/libargon2.pc")
}
b_readline() { at "$1" --with-curses --enable-bracketed-paste-default; }
b_gettext() {
    # gettext-runtime (WRKSRC of the port); only libintl is wanted (ext/gettext of 5.6)
    at "$1" --disable-csharp --disable-java --disable-libasprintf --disable-threads --disable-openmp \
        --disable-acl --with-libiconv-prefix="$P" --without-emacs ac_cv_lib_rt_sched_yield=no
}
# For ImageMagick and FFmpeg:
b_expat() { at "$1" --without-docbook --without-examples --without-tests --without-xmlwf; }
# fontconfig with the paths of the port, so that it reads the configuration, fonts
# and cache of the system; installed through a stage directory (nothing into
# /usr/local outside the tree)
b_fontconfig() {
    st="$work/stage-fontconfig"
    rm -rf "$st"
    (cd "$1" && meson setup _az --prefix="$P" --libdir=lib --sysconfdir=/usr/local/etc --localstatedir=/var \
        --buildtype=release -Doptimization=plain --default-library=static -Db_staticpic=true \
        --wrap-mode=nodownload -Ddoc=disabled -Dtests=disabled -Dtools=disabled -Dnls=disabled \
        -Dcache-build=disabled -Dcache-dir=/var/db/fontconfig -Ddefault-fonts-dirs=/usr/local/share/fonts \
        -Dadditional-fonts-dirs=/usr/local/lib/X11/fonts -Dtemplate-dir=/usr/local/etc/fonts/conf.avail \
        -Dxml-dir=/usr/local/etc/fonts &&
        ninja -C _az -j "$ncpu" && DESTDIR="$st" ninja -C _az install) &&
        cp -R "$st$P/." "$P/"
}
# lcms2 as the port (fast float and threaded plugins), without its tools
b_lcms2() { at "$1" --with-fastfloat --with-threaded --without-jpeg --without-tiff; }
# dav1d as the port, without its tools, tests and examples
b_dav1d() { ms "$1" -Denable_tools=false -Denable_tests=false -Denable_examples=false; }
# the HEVC decoder of libheif (HEIC), no encoder, no tools
b_libde265() {
    cm "$1" -DENABLE_ENCODER=OFF -DENABLE_DECODER=OFF -DENABLE_SDL=OFF -DENABLE_INTERNAL_DEVELOPMENT_TOOLS=OFF
}
# SVT-AV1 (the AV1 encoder of libheif and FFmpeg): the library only, without its
# application and tests; no LTO in the static archive (bitcode for its users), no
# git hash (a release tarball)
b_svtav1() { cm "$1" -DBUILD_APPS=OFF -DBUILD_TESTING=OFF -DNATIVE=OFF -DEXCLUDE_HASH=ON -DSVT_AV1_LTO=OFF; }
# libheif: reading HEIC (libde265) and AVIF (dav1d), writing AVIF (SVT-AV1), built in
# (no plugins); no HEVC encoder (x265), JPEG 2000, VVC or uncompressed codecs, no tools
b_libheif() {
    cm "$1" -DBUILD_TESTING=OFF -DCMAKE_COMPILE_WARNING_AS_ERROR=OFF -DCMAKE_DISABLE_FIND_PACKAGE_Doxygen=ON \
        -DBUILD_DOCUMENTATION=OFF -DWITH_EXAMPLES=OFF -DWITH_GDK_PIXBUF=OFF -DENABLE_PLUGIN_LOADING=OFF \
        -DWITH_LIBSHARPYUV=OFF -DWITH_FUZZERS=OFF -DBUILD_DEVELOPMENT_TOOLS=OFF \
        -DWITH_LIBDE265=ON -DWITH_LIBDE265_PLUGIN=OFF -DWITH_DAV1D=ON -DWITH_DAV1D_PLUGIN=OFF \
        -DWITH_AOM_DECODER=OFF -DWITH_AOM_ENCODER=OFF -DWITH_X265=OFF -DWITH_X264=OFF -DWITH_RAV1E=OFF \
        -DWITH_SvtEnc=ON -DWITH_SvtEnc_PLUGIN=OFF -DWITH_FFMPEG_DECODER=OFF -DWITH_OpenH264_DECODER=OFF -DWITH_OpenH264_ENCODER=OFF \
        -DWITH_JPEG_DECODER=OFF -DWITH_JPEG_ENCODER=OFF -DWITH_OpenJPEG_DECODER=OFF -DWITH_OpenJPEG_ENCODER=OFF \
        -DWITH_OPENJPH_DECODER=OFF -DWITH_OPENJPH_ENCODER=OFF -DWITH_KVAZAAR=OFF -DWITH_UVG266=OFF \
        -DWITH_VVDEC=OFF -DWITH_VVENC=OFF -DWITH_UNCOMPRESSED_CODEC=OFF
}

# The shared build (s_<name>, for S, installed into the stage with DESTDIR; --lib): the
# patched source of the port of the library, as the static build has it (or out of the
# tree, the libraries of the bundled curl), with the options of b_<name>, so that the
# headers and the behaviour are the same; the other libraries of S (the packages of its
# needs line) and what it takes of the ports of this tree (ports_so). so_env (in the
# subshell of the build) leaves nothing of the static tree P to be seen: no -I or -L of
# it, not its pkgconfig, not its bin/; DESTDIR in its environment, which the install of
# make (automake and the like), CMake and meson take, the s_<name> that copy files
# themselves write under $DESTDIR$S. Every library gets RELRO and BIND_NOW and no run
# path: its libraries and those it needs are in S/lib (/usr/local/lib) with the hints of
# ldconfig, as the official ones (until 14.12.2026 the run path /usr/local/azbsd/lib of
# the shared tree).
# ports_of <name>: what the shared build of a library takes of the ports of this tree:
# ssl (the OpenSSL of security/openssl: USES=ssl of its port), zstd (the libzstd of
# archivers/zstd: LIB_DEPENDS of its port); azbsd-lib-ports.sh next to this script writes their
# dependencies into the Makefiles of the ports from it.
ports_of() {
    case "$1" in
        libssh2|libevent) echo ssl ;;
        libzip) echo ssl zstd ;;
    esac
}
# ports_note <name>: those ports in words, for its VERSIONS
ports_note() {
    for w in $(ports_of "$1"); do
        case "$w" in
            ssl) printf ', the OpenSSL of security/openssl' ;;
            zstd) printf ', the libzstd of archivers/zstd' ;;
        esac
    done
}
# pc_to <file.pc> <prefix>: a .pc of a port with its paths in <prefix> (prefix, exec_prefix,
# libdir <prefix>/lib, includedir <prefix>/include), without enginesdir and modulesdir
pc_to() {
    sed -e "s|^prefix=.*|prefix=$2|" -e "s|^exec_prefix=.*|exec_prefix=$2|" -e "s|^libdir=.*|libdir=$2/lib|" \
        -e "s|^includedir=.*|includedir=$2/include|" -e '/^enginesdir=/d' -e '/^modulesdir=/d' "$1"
}
# ports_so [ssl] [zstd]: $work/ports-so, the headers, libraries and .pc files of the ports
# the shared build takes, alone (not the whole of /usr/local/include and /usr/local/lib,
# which have the build tools of the port): OpenSSL (openssl, libssl, libcrypto) of $O,
# libzstd of $L, links, and .pc files of that directory; its -L leaves no run path (no
# -R: libssh2 with --disable-rpath, CMake with its own CMAKE_INSTALL_RPATH). Empty for a
# library that takes none.
ports_so() {
    q="$work/ports-so"
    rm -rf "$q" && mkdir -p "$q/include" "$q/lib" "$q/pkgconfig" || return 1
    for w in "$@"; do
        case "$w" in
            ssl)
                for f in "$O/include/openssl/ssl.h" "$O/lib/libssl.so" "$O/lib/libcrypto.so" "$O/libdata/pkgconfig/openssl.pc"; do
                    [ -e "$f" ] || { echo "== no $f (security/openssl: USES=ssl of the port of the library)"; return 1; }
                done
                ln -sf "$O/include/openssl" "$q/include/openssl" &&
                    ln -sf "$O/lib/libssl.so" "$O/lib/libcrypto.so" "$q/lib/" || return 1
                for pc in openssl libssl libcrypto; do pc_to "$O/libdata/pkgconfig/$pc.pc" "$q" > "$q/pkgconfig/$pc.pc" || return 1; done ;;
            zstd)
                for f in "$L/include/zstd.h" "$L/lib/libzstd.so" "$L/libdata/pkgconfig/libzstd.pc"; do
                    [ -e "$f" ] || { echo "== no $f (archivers/zstd: LIB_DEPENDS of the port of the library)"; return 1; }
                done
                ln -sf "$L/lib/libzstd.so" "$q/lib/" &&
                    ln -sf "$L/include/zstd.h" "$L/include/zstd_errors.h" "$L/include/zdict.h" "$q/include/" || return 1
                pc_to "$L/libdata/pkgconfig/libzstd.pc" "$q" > "$q/pkgconfig/libzstd.pc" || return 1 ;;
            *) echo "== ports_so: $w is neither ssl nor zstd"; return 1 ;;
        esac
    done
}
# ssl_static: the OpenSSL of security/openssl in the static tree (aZ, 12.12.2026 23:23):
# include/openssl a link to the headers of the port, lib/libssl.so and lib/libcrypto.so
# links to its libraries of their SONAME (libssl.so.17, libcrypto.so.17: no archive of
# them in the tree, so the linker takes these), and openssl.pc, libssl.pc and libcrypto.pc
# of the port with the paths of the tree. The static builds find it there (b_libzip,
# b_libevent, libssh2 and curl of build-libcurl.sh: OPENSSL_INCDIR), and so does PHP
# built against the tree on a server (the pkg-config of the tree, the -L of its lib/;
# --with-openssl=<the tree> of PHP 5.6). The package azbsd depends on the package
# openssl (USES=ssl of azbsd/azbsd).
ssl_static() {
    for f in "$O/include/openssl/ssl.h" "$O/lib/libssl.so" "$O/lib/libcrypto.so" \
        "$O/libdata/pkgconfig/openssl.pc" "$O/libdata/pkgconfig/libssl.pc" "$O/libdata/pkgconfig/libcrypto.pc"; do
        [ -e "$f" ] || { echo "== no $f (security/openssl: USES=ssl of azbsd/azbsd)"; return 1; }
    done
    mkdir -p "$P/include" "$P/lib/pkgconfig" || return 1
    [ -L "$P/include/openssl" ] || ln -s "$O/include/openssl" "$P/include/openssl" || return 1
    for l in libssl libcrypto; do
        t="$(realpath "$O/lib/$l.so")" && [ -f "$t" ] || { echo "== no library of $O/lib/$l.so"; return 1; }
        rm -f "$P/lib/$l.so" && ln -s "$t" "$P/lib/$l.so" || return 1
    done
    # without their Libs.private and Requires.private: libssl.so.17 and libcrypto.so.17 are
    # shared and bring what they need, and the static pkg-config (--static) would add the
    # libraries the OpenSSL of the port links (brotli and zstd among them, of which the tree
    # has archives: azbsd-check-links.py, and a PHP built on a server, would take those)
    for pc in openssl libssl libcrypto; do
        pc_to "$O/libdata/pkgconfig/$pc.pc" "$P" | sed -e '/^Libs\.private:/d' -e '/^Requires\.private:/d' > "$P/lib/pkgconfig/$pc.pc" &&
            grep -q '^Name:' "$P/lib/pkgconfig/$pc.pc" || { echo "== no $P/lib/pkgconfig/$pc.pc of $O/libdata/pkgconfig/$pc.pc"; return 1; }
    done
    echo "== the OpenSSL of $O in the static tree: $(ls -l "$P/include/openssl" "$P/lib/libssl.so" "$P/lib/libcrypto.so" | awk '{ print $(NF-2), $(NF-1), $NF }' | tr '\n' ';')"
}
so_env() {
    export CPPFLAGS="-I$S/include"
    export LDFLAGS="-L$S/lib -Wl,-z,relro,-z,now"
    export PKG_CONFIG=pkgconf
    # libdata/pkgconfig, where the packages have their .pc files, and lib/pkgconfig: the
    # patches of some ports put theirs in one of them (freetype2); without both the shared
    # gd found no freetype2 and was built without FreeType, and gd.so of PHP wanted
    # gdFontCacheShutdown (build.yml 42535396922)
    export PKG_CONFIG_LIBDIR="$S/libdata/pkgconfig:$S/lib/pkgconfig:$work/ports-so/pkgconfig:/usr/libdata/pkgconfig"
    export PATH="$S/bin:$path0"
    # the install of every build of it into the stage (see above)
    export DESTDIR="$stage"
}
at_so() {
    src="$1"; shift
    fix_guess "$src"
    (cd "$src" && ./configure --prefix="$S" --libdir="$S/lib" --includedir="$S/include" \
        --disable-static --enable-shared --with-pic "$@" && gmake -j"$ncpu" && gmake install)
}
# cm_so_in <build dir> <source> <options>: no run path in what CMake installs (it takes the
# one of the build out at the install: CMAKE_INSTALL_RPATH empty, given on the command line,
# where it is a cache entry that the default of a project does not replace: libmemcached
# 1.2.0 sets the cache default $ORIGIN in its CMakeConfig.txt, which every library of it had,
# build-jail.yml 49369636925); the static tree out of its search
cm_so_in() {
    bd="$1" src="$2"; shift 2
    LDFLAGS="-L$S/lib -Wl,-z,relro,-z,now" cmake -S "$src" -B "$bd" -G Ninja -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$S" -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_PREFIX_PATH="$S" \
        -DCMAKE_IGNORE_PREFIX_PATH="$P" -DBUILD_SHARED_LIBS=ON -DCMAKE_INSTALL_RPATH= \
        -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DCMAKE_C_FLAGS="$CFLAGS" -DCMAKE_CXX_FLAGS="$CXXFLAGS" "$@" &&
        cmake --build "$bd" -j "$ncpu" && cmake --install "$bd"
}
cm_so() { s="$1"; shift; cm_so_in "$s/_az" "$s" "$@"; }
ms_so() {
    src="$1"; shift
    (cd "$src" && meson setup _az --prefix="$S" --libdir=lib --buildtype=release -Doptimization=plain \
        --default-library=shared --wrap-mode=nodownload "$@" &&
        ninja -C _az -j "$ncpu" && ninja -C _az install)
}
# The libraries of the bundled curl: out of the tree of tools/azbsd-curl-sources.sh (it
# stays as build-libcurl.sh builds it), in $work/obj-so/<name>, with the options
# of build-libcurl.sh; the make variables of notools there keep the autotools
# from running.
so_notools="ACLOCAL=: AUTOCONF=: AUTOMAKE=: AUTOHEADER=: MAKEINFO=:"
so_conf() {
    o="$work/obj-so/$1" s="$2"; shift 2
    rm -rf "$o" && mkdir -p "$o" &&
        (cd "$o" && LIBS= "$s/configure" --prefix="$S" --libdir="$S/lib" --includedir="$S/include" \
            --disable-static --enable-shared --with-pic --disable-dependency-tracking "$@")
}
# shellcheck disable=SC2086
so_mk() { d="$1"; shift; (cd "$work/obj-so/$d" && gmake $so_notools "$@"); }

s_libiconv() {
    fix_guess "$1"
    (cd "$1" && ./configure --prefix="$S" --libdir="$S/lib" --disable-static --enable-shared \
        --disable-nls --enable-extra-encodings am_cv_func_iconv=no && gmake && gmake install) &&
        rm -f "$DESTDIR$S/lib/preloadable_libiconv.so"
}
s_c_ares() {
    so_conf c-ares "$1" --disable-tests && so_mk c-ares -j"$ncpu" -C src/lib && so_mk c-ares -C src/lib install &&
        so_mk c-ares -C include install && so_mk c-ares install-pkgconfigDATA
}
s_nghttp2() { so_conf nghttp2 "$1" --enable-lib-only && so_mk nghttp2 -j"$ncpu" -C lib && so_mk nghttp2 -C lib install; }
s_libidn2() {
    so_conf libidn2 "$1" --disable-nls --with-included-libunistring --with-libiconv-prefix="$S" ac_cv_prog_RONN=true &&
        so_mk libidn2 -j"$ncpu" -C gl && so_mk libidn2 -j"$ncpu" -C unistring && so_mk libidn2 -j"$ncpu" -C lib &&
        so_mk libidn2 -C lib install && so_mk libidn2 install-pkgconfigDATA
}
# brotli and zstd: static only here (build-libcurl.sh compiles them by hand); their shared
# libraries are the ports archivers/brotli and archivers/zstd of this tree (aZ, 12.12.2026
# 20:04), which the packages link, libzip of S too (ports_so)
s_libpsl() {
    # as lib_libpsl of build-libcurl.sh: no list built in (aZ, 19.12.2026: «не надо
    # вшивать»), psl_latest() reads the file of the package public_suffix_list
    # (dns/public_suffix_list, a run dependency of the port dns/libpsl), PSL_DISTFILE
    # (psl_dist_filename()); HAVE_VISIBILITY gives PSL_API the visibility default
    # (include/libpsl.h.in), the rest stays hidden; the year of the copyright line of
    # libpsl.h that of the release (its configure), not that of the build, as
    # lib_libpsl: libpsl.h, so the manifest, stays the same at the new year
    s="$1" o="$work/obj-so/libpsl"
    rm -rf "$o" && mkdir -p "$o/include" "$DESTDIR$S/lib/pkgconfig" "$DESTDIR$S/include" || return 1
    v="$(tr -d ' \n' < "$s/version.txt")"
    IFS=. read -r va vb vc <<EOF
$v
EOF
    y="$(sed -n "s/^COPYRIGHT_YEAR=['\"]\{0,1\}\([0-9]\{4\}\)['\"]\{0,1\}\$/\1/p" "$s/configure")"
    [ -n "$y" ] || { echo "s_libpsl: no COPYRIGHT_YEAR in $s/configure"; return 1; }
    sed -e "s/@LIBPSL_VERSION@/$v/" -e "s/@LIBPSL_VERSION_MAJOR@/$va/" -e "s/@LIBPSL_VERSION_MINOR@/$vb/" \
        -e "s/@LIBPSL_VERSION_PATCH@/$vc/" -e "s/@LIBPSL_VERSION_NUMBER@/$(printf '0x%02x%02x%02x' "$va" "$vb" "$vc")/" \
        -e "s/@COPYRIGHT_YEAR@/$y/" "$s/include/libpsl.h.in" > "$o/include/libpsl.h" &&
        printf '%s\n' '#define HAVE_NL_LANGINFO 1' '#define HAVE_VISIBILITY 1' "#define PACKAGE_VERSION \"$v\"" \
            "#define PSL_DISTFILE \"$L/share/public_suffix_list/public_suffix_list.dat\"" > "$o/config.h" || return 1
    for f in psl lookup_string_in_fixed_set; do
        # shellcheck disable=SC2086
        $CC $CFLAGS -fvisibility=hidden -DHAVE_CONFIG_H -DBUILDING_PSL "-I$o" "-I$o/include" -c "$s/src/$f.c" -o "$o/$f.o" || return 1
    done
    # shellcheck disable=SC2086
    $CC -shared -o "$DESTDIR$S/lib/libpsl.so.5" -Wl,-soname,libpsl.so.5 "$o/psl.o" "$o/lookup_string_in_fixed_set.o" $LDFLAGS &&
        ln -sf libpsl.so.5 "$DESTDIR$S/lib/libpsl.so" && cp "$o/include/libpsl.h" "$DESTDIR$S/include/" &&
        printf '%s\n' "prefix=$S" 'libdir=${prefix}/lib' 'includedir=${prefix}/include' '' 'Name: libpsl' \
            'Description: Public Suffix List C library' "Version: $v" 'Libs: -L${libdir} -lpsl' \
            'Cflags: -I${includedir}' > "$DESTDIR$S/lib/pkgconfig/libpsl.pc"
}
# libssh2: the options of the static one (lib_libssh2 of build-libcurl.sh), with the
# OpenSSL of security/openssl (ports_so; --disable-rpath: no run path of that directory)
# and the zlib of the base system, as the other shared libraries, and without
# the same old algorithms of SSH (ssh2_algos of build-libcurl.sh, aZ 12.11.2026); the
# directory of ports-so out of libssh2.pc, where --with-libssl-prefix put it (Libs.private:
# -L<ports-so>/lib -lssl -L<ports-so>/lib -lcrypto -lz, build-jail.yml 49369636925): libssl
# and libcrypto of security/openssl are in S/lib, as libssh2 itself
s_libssh2() {
    q="$work/ports-so"
    _algos="$(sed -n 's/^ssh2_algos="\(.*\)"$/\1/p' "$files/curl/build-libcurl.sh")"
    [ -n "$_algos" ] || { echo "== no ssh2_algos in $files/curl/build-libcurl.sh"; return 1; }
    so_conf libssh2 "$1" --with-crypto=openssl --with-libssl-prefix="$q" --disable-rpath --with-libz --enable-hidden-symbols \
        --disable-examples-build --disable-docker-tests --disable-sshd-tests CPPFLAGS="$CPPFLAGS $_algos" &&
        so_mk libssh2 -j"$ncpu" -C src && so_mk libssh2 -C src install &&
        so_mk libssh2 install-includeHEADERS install-pkgconfigDATA || return 1
    for pc in "$DESTDIR$S/lib/pkgconfig/libssh2.pc" "$DESTDIR$S/libdata/pkgconfig/libssh2.pc"; do
        [ -f "$pc" ] && sed -i '' -e "s| -L$q/lib||g" -e "s| -I$q/include||g" "$pc"
    done
    return 0
}
# lz4: static only here (b_lz4); its shared library is the port archivers/liblz4 of this tree
# (aZ, 12.12.2026 23:10), which the packages link
s_libxml2() { at_so "$1" --sysconfdir="$S/share" --without-python --with-iconv="$S" --with-zlib --without-icu --without-lzma --without-readline --without-history --with-http; }
s_icu() { at_so "$1" --with-data-packaging=library --disable-layoutex --disable-tests --disable-samples --disable-extras; }
s_oniguruma() { cm_so "$1" -DBUILD_TEST=OFF -DENABLE_POSIX_API=ON; }
# libzip: the OpenSSL of security/openssl and the libzstd of archivers/zstd (ports_so: the
# cache variables of FindZstd.cmake, so that no search goes into /usr/local), out of libzip.pc.
# Its CMakeLists.txt sets CMAKE_INSTALL_RPATH_USE_LINK_PATH on every system but Linux, a
# variable of its own over one of the command line, which put the directory of ports-so it
# links from into the run path of libzip.so (build-jail.yml 49071878720): off, the run path
# is that of cm_so_in alone (none). Out of libzip.pc too: the run path its CMakeLists.txt
# writes into its Libs on BSD (PKG_CONFIG_RPATH, -Wl,-R${libdir}; the official package has
# it too), which gave the run path S/lib to whatever links libzip by its pkg-config: gm of
# graphics/GraphicsMagick had it three times and libGraphicsMagickWand twice (its configure
# copies the -Wl, tokens of pkg-config --libs into LDFLAGS, libtool adds its own;
# build-jail.yml 49369636925); libzip.so is found by the hints of ldconfig, as the others
s_libzip() {
    q="$work/ports-so"
    sed -i '' -e 's/CMAKE_INSTALL_RPATH_USE_LINK_PATH TRUE/CMAKE_INSTALL_RPATH_USE_LINK_PATH FALSE/' "$1/CMakeLists.txt" || return 1
    if grep -q 'CMAKE_INSTALL_RPATH_USE_LINK_PATH TRUE' "$1/CMakeLists.txt"; then
        echo "== libzip: CMAKE_INSTALL_RPATH_USE_LINK_PATH TRUE is still in $1/CMakeLists.txt"
        return 1
    fi
    cm_so "$1" -DENABLE_OPENSSL=ON -DENABLE_GNUTLS=OFF -DENABLE_MBEDTLS=OFF -DENABLE_COMMONCRYPTO=OFF \
        -DENABLE_WINDOWS_CRYPTO=OFF -DENABLE_BZIP2=ON -DENABLE_LZMA=OFF -DENABLE_ZSTD=ON \
        -DBUILD_TOOLS=OFF -DBUILD_REGRESS=OFF -DBUILD_OSSFUZZ=OFF -DBUILD_EXAMPLES=OFF -DBUILD_DOC=OFF \
        -DOPENSSL_ROOT_DIR="$q" -DZstd_INCLUDE_DIR="$q/include" -DZstd_LIBRARY="$q/lib/libzstd.so" || return 1
    for pc in "$DESTDIR$S/lib/pkgconfig/libzip.pc" "$DESTDIR$S/libdata/pkgconfig/libzip.pc"; do
        [ -f "$pc" ] || continue
        sed -i '' -e "s| -L$q/lib||g" -e "s|$q/lib/lib\([a-z]*\)\.so|-l\1|g" -e '/^Libs:/ s| *-Wl,-R[^ ]*||g' "$pc" || return 1
        if grep -q -e '-Wl,-R' -e '-rpath' "$pc"; then
            echo "== libzip: a run path is still in $pc: $(grep -e '-Wl,-R' -e '-rpath' "$pc" | tr '\n' ' ')"
            return 1
        fi
    done
    return 0
}
s_png() { cm_so "$1" -DPNG_SHARED=ON -DPNG_STATIC=OFF -DPNG_TESTS=OFF -DPNG_TOOLS=OFF -DPNG_DEBUG_POSTFIX=""; }
s_mozjpeg() {
    cm_so "$1" -DENABLE_SHARED=ON -DENABLE_STATIC=OFF -DWITH_JPEG8=ON -DWITH_SIMD=ON -DREQUIRE_SIMD=OFF \
        -DWITH_ARITH_DEC=OFF -DWITH_ARITH_ENC=OFF -DWITH_12BIT=OFF -DWITH_JAVA=OFF -DWITH_JPEG7=OFF \
        -DWITH_TURBOJPEG=OFF -DPNG_SUPPORTED=OFF -DWITH_MEM_SRCDST=ON -DFORCE_INLINE=ON \
        -DCMAKE_INSTALL_LIBDIR="$S/lib" -DCMAKE_INSTALL_INCLUDEDIR="$S/include" \
        -DCMAKE_INSTALL_BINDIR="$S/bin" -DCMAKE_INSTALL_MANDIR="$S/share/man" \
        -DCMAKE_INSTALL_DOCDIR="$S/share/doc/mozjpeg"
}
s_webp() {
    at_so "$1" --enable-libwebpdecoder --enable-libwebpdemux --enable-libwebpmux --disable-gl --disable-sdl \
        --disable-png --disable-jpeg --disable-tiff --disable-gif --disable-wic
}
s_freetype2() {
    cm_so "$1" -DFT_REQUIRE_ZLIB=ON -DFT_DISABLE_BZIP2=OFF -DFT_DISABLE_PNG=ON -DFT_DISABLE_HARFBUZZ=ON \
        -DFT_DISABLE_BROTLI=ON
}
s_gd() {
    for f in /usr/local/include/libimagequant.h /usr/local/lib/libimagequant.so; do
        [ -e "$f" ] || { echo "== no $f (the package libimagequant of graphics/libimagequant)"; return 1; }
    done
    q="$work/liq-so"
    mkdir -p "$q/include" "$q/lib" &&
        ln -sf /usr/local/include/libimagequant.h "$q/include/libimagequant.h" &&
        ln -sf /usr/local/lib/libimagequant.so "$q/lib/libimagequant.so" || return 1
    (cd "$1" && autoreconf -fi) &&
        at_so "$1" --enable-gd-formats --with-zlib --with-png="$S" --with-jpeg="$S" --with-webp="$S" \
            --with-freetype="$S" --without-fontconfig --without-xpm --without-x --without-tiff \
            --without-avif --without-heif --without-raqm --with-liq="$q" --with-libiconv-prefix="$S" &&
        grep -q '^#define HAVE_LIBIMAGEQUANT 1' "$1/src/config.h" ||
        { echo "== gd: configure found no libimagequant (src/config.h)"; return 1; }
    # the directory of the work out of gdlib.pc (Libs.private: -limagequant)
    for pc in "$DESTDIR$S/lib/pkgconfig/gdlib.pc" "$DESTDIR$S/libdata/pkgconfig/gdlib.pc"; do
        [ -f "$pc" ] && sed -i '' "s| -L$q/lib||g" "$pc"
    done
    return 0
}
s_libmcrypt() { (CFLAGS="$CFLAGS $mcrypt_cflags"; export CFLAGS; at_so "$1"); }
s_libmemcached() {
    cm_so "$1" -DENABLE_SASL=OFF -DBUILD_TESTING=OFF -DBUILD_DOCS=OFF -DBUILD_DOCSONLY=OFF \
        -DENABLE_HASH_FNV64=ON -DENABLE_HASH_HSIEH=ON -DENABLE_HASH_MURMUR=ON -DENABLE_MEMASLAP=OFF
}
s_libsodium() { at_so "$1"; }
s_argon2() {
    # the shared library as the port security/libargon2 builds it (SO_LDFLAGS with the
    # soname libargon2.so.0), -march=$cputype and no -g as b_argon2
    argon2_nodebug "$1" &&
    (cd "$1" && gmake libargon2.so OPTTARGET="$cputype" SO_LDFLAGS="-shared -Wl,-soname=libargon2.so.0 $LDFLAGS" &&
        mkdir -p "$DESTDIR$S/include" "$DESTDIR$S/lib/pkgconfig" && cp include/argon2.h "$DESTDIR$S/include/" &&
        install -m 755 libargon2.so "$DESTDIR$S/lib/libargon2.so.0" && ln -sf libargon2.so.0 "$DESTDIR$S/lib/libargon2.so" &&
        printf '%s\n' "prefix=$S" 'libdir=${prefix}/lib' 'includedir=${prefix}/include' '' \
            'Name: libargon2' 'Description: Argon2 password hashing' 'Version: 20190702' \
            'Libs: -L${libdir} -largon2' 'Libs.private: -lpthread' 'Cflags: -I${includedir}' > "$DESTDIR$S/lib/pkgconfig/libargon2.pc")
}
# SHLIB_LIBS, the libraries that shlib/Makefile of readline links libreadline.so
# with, gets libncursesw of the base system (the curses of b_readline), so that
# libreadline.so names it itself and a module that links only -lreadline loads.
# DESTDIR on the command line of its install: Makefile.in, shlib/Makefile.in and
# doc/Makefile.in of readline set "DESTDIR =" themselves, which wins over the DESTDIR of
# the environment (so_env), so its install went into S of the machine and left the stage
# empty (build-jail.yml 49369636925: no shared library of readline in the stage)
s_readline() {
    fix_guess "$1"
    (cd "$1" && ./configure --prefix="$S" --libdir="$S/lib" --includedir="$S/include" \
        --disable-static --enable-shared --with-curses --enable-bracketed-paste-default &&
        gmake -j"$ncpu" SHLIB_LIBS=-lncursesw && gmake install SHLIB_LIBS=-lncursesw DESTDIR="$DESTDIR")
}
s_gettext() {
    at_so "$1" --disable-csharp --disable-java --disable-libasprintf --disable-threads --disable-openmp \
        --disable-acl --with-libiconv-prefix="$S" --without-emacs ac_cv_lib_rt_sched_yield=no
}
s_expat() { at_so "$1" --without-docbook --without-examples --without-tests --without-xmlwf; }
s_lcms2() { at_so "$1" --with-fastfloat --with-threaded --without-jpeg --without-tiff; }
s_dav1d() { ms_so "$1" -Denable_tools=false -Denable_tests=false -Denable_examples=false; }
s_libde265() {
    cm_so "$1" -DENABLE_ENCODER=OFF -DENABLE_DECODER=OFF -DENABLE_SDL=OFF -DENABLE_INTERNAL_DEVELOPMENT_TOOLS=OFF
}
s_svtav1() { cm_so "$1" -DBUILD_APPS=OFF -DBUILD_TESTING=OFF -DNATIVE=OFF -DEXCLUDE_HASH=ON; }
s_libheif() {
    cm_so "$1" -DBUILD_TESTING=OFF -DCMAKE_COMPILE_WARNING_AS_ERROR=OFF -DCMAKE_DISABLE_FIND_PACKAGE_Doxygen=ON \
        -DBUILD_DOCUMENTATION=OFF -DWITH_EXAMPLES=OFF -DWITH_GDK_PIXBUF=OFF -DENABLE_PLUGIN_LOADING=OFF \
        -DWITH_LIBSHARPYUV=OFF -DWITH_FUZZERS=OFF -DBUILD_DEVELOPMENT_TOOLS=OFF \
        -DWITH_LIBDE265=ON -DWITH_LIBDE265_PLUGIN=OFF -DWITH_DAV1D=ON -DWITH_DAV1D_PLUGIN=OFF \
        -DWITH_AOM_DECODER=OFF -DWITH_AOM_ENCODER=OFF -DWITH_X265=OFF -DWITH_X264=OFF -DWITH_RAV1E=OFF \
        -DWITH_SvtEnc=ON -DWITH_SvtEnc_PLUGIN=OFF -DWITH_FFMPEG_DECODER=OFF -DWITH_OpenH264_DECODER=OFF -DWITH_OpenH264_ENCODER=OFF \
        -DWITH_JPEG_DECODER=OFF -DWITH_JPEG_ENCODER=OFF -DWITH_OpenJPEG_DECODER=OFF -DWITH_OpenJPEG_ENCODER=OFF \
        -DWITH_OPENJPH_DECODER=OFF -DWITH_OPENJPH_ENCODER=OFF -DWITH_KVAZAAR=OFF -DWITH_UVG266=OFF \
        -DWITH_VVDEC=OFF -DWITH_VVENC=OFF -DWITH_UNCOMPRESSED_CODEC=OFF
}
# Shared only (deps.conf), for the PHP modules sqlite3 and pdo_sqlite, gmp, xsl, ffi, tidy:
# sqlite3 as the port with its default options (CPPFLAGS and OPTIONS of
# databases/sqlite3), one make job (MAKE_JOBS_UNSAFE); the library, its headers and
# sqlite3.pc only (main.mk: the target so, install-dll, install-headers, install-pc).
# Its code generators run with the tclsh of the port's USES=tcl:build (lang/tcl86
# of --tools), else with the jimsh it builds itself (B.tclsh of main.mk).
s_sqlite3() {
    tclsh=""
    [ -x /usr/local/bin/tclsh8.6 ] && tclsh="--with-tclsh=/usr/local/bin/tclsh8.6"
    (CPPFLAGS="$CPPFLAGS -DHAVE_FCHOWN=1 -DHAVE_FDATASYNC=1 -DHAVE_GMTIME_R=1 -DHAVE_ISNAN=1 \
-DHAVE_LOCALTIME_R=1 -DHAVE_LSTAT=1 -DHAVE_MALLOC_USABLE_SIZE=1 -DHAVE_PREAD=1 -DHAVE_PWRITE=1 \
-DHAVE_READLINK=1 -DHAVE_STRCHRNUL=1 -DHAVE_STRERROR_R=1 -DHAVE_USLEEP=1 -DSQLITE_DEFAULT_FILE_PERMISSIONS=0644 \
-DSQLITE_OS_UNIX=1 -DSQLITE_STRICT_SUBTYPE=1 -DSQLITE_ENABLE_DBPAGE_VTAB=1 -DSQLITE_ENABLE_DBSTAT_VTAB=1 \
-DSQLITE_ENABLE_FTS3_TOKENIZER=1 -DSQLITE_ENABLE_FTS3_PARENTHESIS=1 -DSQLITE_ENABLE_COLUMN_METADATA=1 \
-DSQLITE_SECURE_DELETE=1 -DSQLITE_ENABLE_UNLOCK_NOTIFY=1 -DSQLITE_USE_URI=1"
        export CPPFLAGS
        cd "$1" && ./configure --prefix="$S" --libdir="$S/lib" --includedir="$S/include" \
            --soname=legacy --linemacros --enable-load-extension --fts3 --fts4 --fts5 --rtree --session \
            --with-tempstore=no --disable-tcl --disable-static OPTIONS='-lm -lpthread' $tclsh &&
            gmake so && gmake install-dll install-headers install-pc)
}
# gmp for the generic host of the ports (config.guess of fix_guess), fat: with the
# code of every x86-64 CPU, it takes the one of the CPU it runs on at run time. On
# a server it is built with CPU_OPTS (code for the CPU of that machine); this one
# is built on the CPU of the CI runner for every server of the level, so fat is
# the safe way to the same speed. No C++.
# the manual is not built (doc/ out of SUBDIRS, as the port with INFO off: OPTIONS_UNSET
# of the servers); with INFO on the port removes doc/gmp.info and needs makeinfo
s_gmp() { sed -i '' -e '/^SUBDIRS/ s|doc||' "$1/Makefile.in" && at_so "$1" --disable-cxx --enable-fat; }
s_libxslt() { at_so "$1" --without-python --without-crypto --without-plugins; }
# libffi: --undefined-version for lld (the base and LLVM 23: the version script names
# symbols a target does not have, which lld 16 and later refuse); GCC links with the ld of
# the binutils, which takes them (lib-bench3.sh: the flag for the two clangs only)
s_libffi() {
    (case "$CC" in *gcc[0-9]*) ;; *) LDFLAGS="$LDFLAGS -Wl,--undefined-version"; export LDFLAGS ;; esac
        at_so "$1" --disable-multi-os-directory --disable-docs)
}
# libevent: as the static one (b_libevent), with the OpenSSL of security/openssl of this tree
# (libevent_openssl), for databases/memcached
# libevent_openssl: the OpenSSL of security/openssl by its pkg-config (ports_so), out of its .pc
# (those of the stage, where its install puts them; S of the machine has none of it)
s_libevent() {
    at_so "$1" --enable-openssl --enable-thread-support --disable-samples --disable-libevent-regress || return 1
    for pc in "$DESTDIR$S"/lib/pkgconfig/libevent*.pc; do
        [ -f "$pc" ] && sed -i '' -e "s| -L$work/ports-so/lib||g" -e "s| -I$work/ports-so/include||g" "$pc"
    done
    return 0
}
# x264 as the port (options ASM, LTO and OPTIMIZED_CFLAGS on), the library only, for
# multimedia/ffmpeg
s_x264() { ms_so "$1" -Dcli=false -Dasm=enabled -Db_lto=true; }
# xxhash: libxxhash.so, its headers and pkg-config file (not xxhsum), for net/rsync
s_xxhash() {
    (cd "$1" && gmake -j"$ncpu" libxxhash libxxhash.pc PREFIX="$S" LIBDIR="$S/lib" PKGCONFIGDIR="$S/lib/pkgconfig" &&
        gmake install_libxxhash install_libxxhash.includes install_libxxhash.pc PREFIX="$S" LIBDIR="$S/lib" \
            PKGCONFIGDIR="$S/lib/pkgconfig")
}
# libmaxminddb, for www/mod_maxminddb (and nginx later); not its tests; without the
# AM_CFLAGS of its common.mk, -O2 -g (no debug in our builds, aZ 17.11.2026; the -O3 of
# CFLAGS comes after it): empty on the command line of gmake, which its sub-makes get
s_libmaxminddb() {
    src="$1"; shift
    fix_guess "$src"
    (cd "$src" && ./configure --prefix="$S" --libdir="$S/lib" --includedir="$S/include" \
        --disable-static --enable-shared --with-pic --disable-tests &&
        gmake -j"$ncpu" AM_CFLAGS= && gmake install AM_CFLAGS=)
}
# libuv and liburcu (all its flavours), for dns/bind-tools; as their ports; libuv
# without the -g its configure appends to AM_CFLAGS (CC_CHECK_CFLAG_APPEND([-g]) of
# configure.ac): the cache variable of that check says no (no debug in our builds,
# aZ 17.11.2026)
s_libuv() { at_so "$1" --disable-maintainer-mode cc_cv_cflags_werror__g=no; }
s_liburcu() { at_so "$1"; }
# libyaml: libyaml.so, yaml.h and yaml-0.1.pc, as the port (its one target), for lang/ruby34
s_libyaml() { at_so "$1"; }
# fmt, for databases/mariadb1011-server and -client (which take it header-only,
# FMT_HEADER_ONLY): its headers and libfmt.so, as the port (FMT_OS, no tests, docs
# or module; FULL_CACHE_DRAGONBOX, its default option)
s_fmt() {
    (CXXFLAGS="$CXXFLAGS -DFMT_USE_FULL_CACHE_DRAGONBOX=1" && cm_so "$1" -DFMT_OS=ON -DFMT_DOC=OFF -DFMT_TEST=OFF \
        -DFMT_FUZZ=OFF -DFMT_MODULE=OFF -DFMT_PEDANTIC=OFF -DFMT_SYSTEM_HEADERS=OFF -DFMT_WERROR=OFF -DFMT_CUDA_TEST=OFF)
}
# tidy: the library only (no program, no manual page); the static libtidy it builds anyway goes in finish
# lib/libtidy5.so as the port names it (its post-install renames libtidy.so; its patch makes
# tidy.pc say -ltidy5, and ext/tidy of PHP takes libtidy5 first); libtidy.so stays too
# APR and APR-util of devel/apr1 (both in its work directory; $1 is apr), shared
# only, for www/apache24 and the modules Apache loads. apr as the port (its
# APR_CONF_ARGS; IPv6, an option of the port on by default), its build files (the
# libtool and rules apxs and the modules take) in share/apr/build-1;
# APR-util as the port without its options (autoreconf for its patch of
# build/dbm.m4, as the port), against apr of its build directory, as the port (apr is
# in the stage, not in S: --with-apr=${APR_WRKDIR} and its include/ first), with the
# expat of textproc/expat2 of this tree and the DBM of its own
# (SDBM): no Berkeley DB, GDBM or NDBM, no database, LDAP or crypto drivers
# S-Lang, the screen library of misc/mc (aZ, 20.11.2026): the library alone (src/:
# libslang.so.2, slang.h, slcurses.h; slang.pc), not slsh and the modules of the port
# (iconv, onig, pcre, png, zlib); one job, as the port (MAKE_JOBS_UNSAFE); its documents
# out. The terminal descriptions: the termcap of the base system (USE_TERMCAP, -ltermcap,
# which is libtinfow), as the port has it: FreeBSD has no terminfo directory, and
# configure takes S-Lang's own reader of one when the build machine has one, which
# would find no terminal on a server; so it is checked. libslang.so linked with that
# termcap library (ELF_DEP_LIBS of configure has only $(DL_LIB) -lm -lc, and -ltermcap
# goes to the programs alone, Libs.private of slang.pc): with BIND_NOW (the -z now of
# the shared tree) a program that does not link libtinfow itself stops at load with
# tgetent undefined; the port links -lncurses for it (LDFLAGS)
s_slang() {
    fix_guess "$1"
    (cd "$1" && ./configure --prefix="$S" --libdir="$S/lib" --includedir="$S/include" \
        --with-pkgconfigdir="$S/lib/pkgconfig" --without-iconv --without-onig --without-pcre \
        --without-png --without-z &&
        { grep -q '^#define USE_TERMCAP 1' src/sysconf.h ||
            { echo "== slang: no USE_TERMCAP in src/sysconf.h (a terminfo directory on the build machine)"; exit 1; }; } &&
        gmake -C src elf 'ELF_DEP_LIBS=$(DL_LIB) -ltermcap -lm -lc' &&
        gmake -C src install-elf 'ELF_DEP_LIBS=$(DL_LIB) -ltermcap -lm -lc' && gmake install-pkgconfig &&
        rm -rf "$DESTDIR$S/share/doc/slang") &&
        { readelf -d "$DESTDIR$S/lib/libslang.so" | grep -qE 'NEEDED.*\[lib(tinfo|ncurses|termcap)' ||
            { echo "== slang: libslang.so has no NEEDED termcap library (tgetent of USE_TERMCAP)"; return 1; }; }
}
# libltdl of GNU libtool, the loader of the modules of the event broker of net-mgmt/nagios4 (aZ,
# 16.12.2026 21:40): its directory libltdl of the release (WRKSRC of devel/libltdl), as the
# port (--enable-ltdl-install, the libtool fixes of USES=libtool above); libltdl.so.7, ltdl.h
# and include/libltdl/
s_libltdl() { at_so "$1" --enable-ltdl-install; }
# APR (its head above S-Lang): apr-1-config and apu-1-config of the stage without the
# directories of the work, which their configure writes into APR_SOURCE_DIR, APR_BUILD_DIR,
# APU_SOURCE_DIR and APU_BUILD_DIR (build-jail.yml 49369636925): empty. Installed, with the
# location=installed their make install writes, the scripts read them for --srcdir only,
# every other answer is of the installed paths (apr-config.in of APR 1.7.6, apu-config.in of
# APR-util 1.6.6); nothing of this tree asks --srcdir (apache24, apxs, find_apr.m4)
s_apr() {
    fix_guess "$1"
    apu="$(ls -d "$1"/../apr-util-* 2> /dev/null | head -n 1)"
    [ -n "$apu" ] || { echo "== no apr-util next to $1"; return 1; }
    (cd "$1" && ./configure --prefix="$S" --libdir="$S/lib" --disable-static --enable-shared \
        --with-installbuilddir="$S/share/apr/build-1" --enable-threads --enable-posix-shm \
        --with-devrandom --enable-ipv6 && gmake -j"$ncpu" && gmake install) &&
        (cd "$apu" && autoreconf -f -i && CPPFLAGS="-I$1/include $CPPFLAGS" ./configure --prefix="$S" --libdir="$S/lib" \
            --with-apr="$1" --with-expat="$S" --without-berkeley-db --without-gdbm \
            --without-ndbm --without-ldap --without-mysql --without-pgsql --without-sqlite3 \
            --without-sqlite2 --without-odbc --without-crypto --without-openssl --without-nss &&
            gmake -j"$ncpu" && gmake install) || return 1
    for c in apr-1-config:APR apu-1-config:APU; do
        f="$DESTDIR$S/bin/${c%%:*}" v="${c#*:}"
        grep -q '^location=installed$' "$f" 2> /dev/null ||
            { echo "== apr: no $f with location=installed"; return 1; }
        sed -i '' -e "s|^${v}_SOURCE_DIR=.*|${v}_SOURCE_DIR=\"\"|" -e "s|^${v}_BUILD_DIR=.*|${v}_BUILD_DIR=\"\"|" "$f" &&
            [ "$(grep -c -E "^${v}_(SOURCE|BUILD)_DIR=\"\"$" "$f")" = 2 ] ||
            { echo "== apr: ${v}_SOURCE_DIR and ${v}_BUILD_DIR of $f not emptied"; return 1; }
    done
    return 0
}
s_tidy() {
    cm_so "$1" -DBUILD_SHARED_LIB=ON -DSUPPORT_CONSOLE_APP=OFF &&
        ln -sf "$(readlink "$DESTDIR$S/lib/libtidy.so")" "$DESTDIR$S/lib/libtidy5.so"
}

# lic <name> <source> <directory>: the licence files of a library into the directory
# (licd: LICENSES/ of the static tree, or of the stage of --lib; libpng 1.6.59 has a
# directory LICENSES too)
lic() {
    mkdir -p "$3"
    for f in "$2"/COPYING* "$2"/LICENSE* "$2"/LICENCE* "$2"/PATENTS* "$2"/COPYRIGHT*; do
        [ -e "$f" ] && cp -R "$f" "$3/$1-${f##*/}"
    done
    return 0
}

# take_args <name> <port>: the make arguments that build the release of the take
# line of <name> instead of the port's distfiles, after fetching the file into
# DISTDIR and checking its SHA-256; nothing when there is no take line. The
# version goes to $take_ver.
take_args() {
    take_ver=""
    t="$(take_of "$1")"
    [ -n "$t" ] || return 0
    set -- $t "$2"
    take_ver="$1"
    # several addresses of the same file, separated by commas: the first one that works
    tf="${2%%,*}"; tf="${tf##*/}"
    mkdir -p "$work/distfiles"
    if [ ! -f "$work/distfiles/$tf" ] || [ "$(sha256 -q "$work/distfiles/$tf")" != "$3" ]; then
        rm -f "$work/distfiles/$tf"
        if [ -f "$takedist/$tf" ] && [ "$(sha256 -q "$takedist/$tf")" = "$3" ]; then
            # a distfile of the port azbsd/azbsd (its fetch phase, checked against its
            # distinfo), or fetched before the build some other way
            cp "$takedist/$tf" "$work/distfiles/$tf"
            echo "== $tf: from $takedist" >&2
        else
            # every address up to three times: a release file of GitHub sometimes stalls
            echo "== $tf: not in $takedist, fetched here" >&2
            for try in 1 2 3; do
                for u in $(echo "$2" | tr ',' ' '); do
                    fetch -q -T 60 -o "$work/distfiles/$tf" "$u" && break 2
                    echo "== fetch $u failed (try $try of 3)" >&2
                    rm -f "$work/distfiles/$tf"
                done
                [ "$try" = 3 ] || sleep $((try * 15))
            done
        fi
        [ -f "$work/distfiles/$tf" ] || return 1
    fi
    if [ "$(sha256 -q "$work/distfiles/$tf")" != "$3" ]; then
        echo "== $tf: SHA-256 $(sha256 -q "$work/distfiles/$tf"), not $3 as in deps.conf" >&2
        return 1
    fi
    printf 'TIMESTAMP = %s\nSHA256 (%s) = %s\nSIZE (%s) = %s\n' "$(date +%s)" "$tf" "$3" "$tf" \
        "$(stat -f %z "$work/distfiles/$tf")" > "$work/distinfo-take-$n"
    wd="$(pmake "$5" -V WRKDIR)"
    pd="$files/deps/$n-$take_ver"
    # its own DISTDIR: the ports' one (AZBSD_DISTDIR) may not be writable
    printf '%s\n' "DISTDIR=$work/distfiles" "DISTFILES=$tf" "PATCHFILES=" "DISTINFO_FILE=$work/distinfo-take-$n" "WRKSRC=$wd/$4"
    if [ -d "$pd" ]; then printf '%s\n' "PATCHDIR=$pd"; fi
}

# One library: fetch, check, extract and patch with the ports framework, then build
# it as the mode says, when its kinds in deps.conf have it: --static into P
# (b_<name>), --lib into S (s_<name>), in the work directory of its port; one log,
# one line of the summary with the status of each ("-": not built here).
build_one() {
    n="$1"
    port="$(port_of "$n")"
    log="$res/$n.log"
    start=$(date +%s)
    if [ "$port" = bundle ]; then build_bundle "$n"; return; fi
    targs="$(take_args "$n" "$port" 2>"$res/$n.take")"
    trc=$?
    take_of "$n" | grep -q . && take_ver="$(take_of "$n" | awk '{ print $1 }')" || take_ver=""
    # shellcheck disable=SC2086
    src="$(pmake "$port" $targs -V WRKSRC 2>/dev/null)"
    # shellcheck disable=SC2086
    wd="$(pmake "$port" $targs -V WRKDIR 2>/dev/null)"
    (
        if [ "$trc" != 0 ]; then cat "$res/$n.take"; echo "== $n: the release of the take line could not be had"; exit 1; fi
        if [ -n "$take_ver" ]; then
            echo "== $n: $port at $ports_commit with the release $take_ver of the take line in deps.conf:"
            # the failed tries before the one that worked
            [ ! -s "$res/$n.take" ] || cat "$res/$n.take"
            printf '   %s\n' $targs
        else
            echo "== $n: $port at $ports_commit"
        fi
        # shellcheck disable=SC2086
        pmake "$port" $targs clean >/dev/null 2>&1
        [ -n "$wd" ] && [ -n "$src" ] || { echo "== no WRKDIR or WRKSRC of $port (make -V)"; exit 1; }
        # shellcheck disable=SC2086
        pmake "$port" $targs patch || { echo "make patch failed"; exit 1; }
        # a fix the port lacks (a vulnerability that touches us, or a bug we have; rule
        # of 04.11.2026): files/deps/<name>-<version>.patch, -p0 as those of files/curl,
        # after the patches of the port (or of the take line); one for another version
        # than the one built stops the build, so that it gets reviewed
        # shellcheck disable=SC2086
        xv="${take_ver:-$(pmake "$port" $targs -V DISTVERSION 2>/dev/null)}"
        for xp in "$files/deps/$n"-*.patch; do
            [ -f "$xp" ] || continue
            if [ "$xp" != "$files/deps/$n-$xv.patch" ]; then
                echo "== ${xp##*/}: for another version of $n than $xv: bring it up to $xv or drop it"; exit 1
            fi
            echo "== ${xp##*/} (files/deps)"
            (cd "$src" && patch -p0 -s -f < "$xp") || { echo "== ${xp##*/} does not apply"; exit 1; }
        done
        # what the configure stage of the framework fixes in the sources before configure,
        # which make patch does not do: FreeBSD 1x taken for 1.x by old autotools
        # (run-autotools-fixup) and the libtool fixes of USES=libtool (patch-libtool);
        # without them the old libtool of libmcrypt builds no shared library
        for fx in run-autotools-fixup patch-libtool; do
            # shellcheck disable=SC2086
            pmake "$port" $targs "$fx" 2> /dev/null || true
        done
        echo "== source: $src"
        lic "$n" "$src" "$licd"
    ) > "$log" 2>&1
    prc=$?
    st_s=-; st_d=-
    if [ "$mode" = static ] && has_kind "$n" static; then
        st_s=FAIL
        if [ "$prc" = 0 ] && (
            echo "== static build into $P"
            case " $cc_base " in *" $n "*) base_env "$n" static ;; esac
            stamp "$work/stamp-$n" "$P"
            "b_$n" "$src" || exit 1
            # every library leaves a static archive of its own in lib/ (mozjpeg did not)
            if [ -z "$(find "$P/lib" -maxdepth 1 -name '*.a' -newer "$work/stamp-$n" | head -n 1)" ]; then
                echo "== no new static library of $n in $P/lib"; exit 1
            fi
        ) >> "$log" 2>&1; then st_s=OK; fi
    fi
    if [ "$mode" = lib ] && has_kind "$n" shared; then
        st_d=FAIL
        if [ "$prc" = 0 ] && (
            echo "== shared build for $S, installed into the stage $stage"
            so_env
            case " $gcc_so " in *" $n "*) gcc_env "$n" || exit 1 ;; esac
            case " $cc_base " in *" $n "*) base_env "$n" shared ;; esac
            "s_$n" "$src" || exit 1
            if [ -z "$(find "$R/lib" -maxdepth 1 -name '*.so*' 2> /dev/null | head -n 1)" ]; then
                echo "== no shared library of $n in $R/lib"; exit 1
            fi
        ) >> "$log" 2>&1; then st_d=OK; fi
    fi
    owned "$n" "${take_ver:-$(pmake "$port" -V PORTVERSION 2>/dev/null)}"
    rc=0
    [ "$prc" = 0 ] && [ "$st_s" != FAIL ] && [ "$st_d" != FAIL ] || rc=1
    ver="$(pmake "$port" -V PKGVERSION 2>/dev/null)"
    pkgname="$(pmake "$port" -V PKGNAME 2>/dev/null)"
    if [ -n "$take_ver" ]; then
        # the name pkg audit knows, with the version taken and the epoch of the port
        epoch="$(pmake "$port" -V PORTEPOCH 2>/dev/null)"
        case "$epoch" in ""|0) epoch="" ;; *) epoch=",$epoch" ;; esac
        pkgname="${pkgname%-*}-$take_ver$epoch"
        ver="$take_ver (port: $ver)"
    fi
    summ "$n" "$ver" "$port"
    return "$rc"
}

# summ <name> <version> <port>: the line of the summary (st_s, st_d, rc, start), the
# line of built.txt (pkgname) when it built, the end of the log when not
summ() {
    if [ "$rc" = 0 ]; then
        printf '%-14s static %-4s shared %-4s %-22s %-24s %4ss\n' "$1" "$st_s" "$st_d" "$2" "$3" "$(( $(date +%s) - start ))" >> "$res/summary.txt"
        printf '%s %s %s\n' "$1" "$pkgname" "$3" >> "$res/built.txt"
    else
        printf '%-14s static %-4s shared %-4s %-22s %-24s %4ss (azbsd-results/%s.log)\n' "$1" "$st_s" "$st_d" "$2" "$3" "$(( $(date +%s) - start ))" "$1" >> "$res/summary.txt"
        tail -n 25 "$log" > "$res/$1.tail"
    fi
    say "$1: static $st_s, shared $st_d"
}

# One library of the bundled curl (port "bundle" in deps.conf): the sources of
# tools/azbsd-curl-sources.sh (--static: all of them, once per run; --lib: its own,
# --only), built by files/curl/build-libcurl.sh as for --with-curl=bundled (--static;
# curl takes its libraries into libcurl.a with their symbols local: swoole carries a
# copy of nghttp2, libzip links zstd), or by s_<name> (--lib), out of the source tree,
# which stays as it is.
bundle_ver() {
    if [ "$1" = curl ]; then
        sed -n 's/^#define LIBCURL_VERSION "\(.*\)"$/\1/p' "$work/curl-src/libcurl/include/curl/curlver.h"
    else
        awk -v n="$1" '$1 == n { print $2 }' "$work/curl-src/deps/VERSIONS"
    fi
}
build_bundle() {
    n="$1"
    if [ "$n" = curl ]; then bs="$work/curl-src/libcurl"; else bs="$work/curl-src/deps/$n"; fi
    (
        echo "== $n: the bundled curl (files/curl.conf, files/curl-deps.conf)"
        if [ "$mode" = lib ]; then
            # its release file, a distfile of its port
            CURL_DISTFILES="${CURL_DISTFILES:-$takedist}" AZBSD_FILESDIR="$files" \
                sh "$tools/azbsd-curl-sources.sh" --only "$n" "$work/curl-src" || { echo "tools/azbsd-curl-sources.sh --only $n failed"; exit 1; }
        elif [ ! -f "$work/curl-src/deps/VERSIONS" ]; then
            # the release files: distfiles of the port azbsd/azbsd (AZBSD_TAKE_DISTFILES)
            CURL_DISTFILES="${CURL_DISTFILES:-$takedist}" AZBSD_FILESDIR="$files" \
                sh "$tools/azbsd-curl-sources.sh" "$work/curl-src" || { echo "tools/azbsd-curl-sources.sh failed"; exit 1; }
        fi
        lic "$n" "$bs" "$licd"
    ) > "$log" 2>&1
    prc=$?
    st_s=-; st_d=-
    if [ "$mode" = static ] && has_kind "$n" static; then
        st_s=FAIL
        if [ "$prc" = 0 ] && (
            echo "== static build into $P"
            case " $cc_base " in *" $n "*) base_env "$n" static ;; esac
            stamp "$work/stamp-$n" "$P"
            b="$files/curl/build-libcurl.sh"
            case "$n" in
                # the OpenSSL of the tree (ssl_static) for curl and libssh2: OPENSSL_INCDIR of build-libcurl.sh
                curl) LIBICONV_PREFIX="$P" OPENSSL_INCDIR="$P/include" OBJDIR="$work/obj-curl" sh "$b" --curl "$bs" "$P" "$P" ;;
                libidn2) LIBICONV_PREFIX="$P" OBJDIR="$work/obj-curl" sh "$b" --lib libidn2 "$bs" "$P" ;;
                *) OPENSSL_INCDIR="$P/include" OBJDIR="$work/obj-curl" sh "$b" --lib "$n" "$bs" "$P" ;;
            esac || exit 1
            if [ -z "$(find "$P/lib" -maxdepth 1 -name '*.a' -newer "$work/stamp-$n" | head -n 1)" ]; then
                echo "== no new static library of $n in $P/lib"; exit 1
            fi
        ) >> "$log" 2>&1; then st_s=OK; fi
    fi
    if [ "$mode" = lib ] && has_kind "$n" shared; then
        st_d=FAIL
        if [ "$prc" = 0 ] && (
            echo "== shared build for $S, installed into the stage $stage"
            so_env
            case " $gcc_so " in *" $n "*) gcc_env "$n" || exit 1 ;; esac
            case " $cc_base " in *" $n "*) base_env "$n" shared ;; esac
            "s_$(printf '%s' "$n" | tr - _)" "$bs" || exit 1
            if [ -z "$(find "$R/lib" -maxdepth 1 -name '*.so*' 2> /dev/null | head -n 1)" ]; then
                echo "== no shared library of $n in $R/lib"; exit 1
            fi
        ) >> "$log" 2>&1; then st_d=OK; fi
    fi
    owned "$n" "$(bundle_ver "$n")"
    rc=0
    [ "$prc" = 0 ] && [ "$st_s" != FAIL ] && [ "$st_d" != FAIL ] || rc=1
    ver="$(bundle_ver "$n")"
    # the names of the ports for pkg audit: libnghttp2, and the epoch of archivers/brotli
    # (PORTEPOCH 1: VuXML has "brotli < 1.2.1,1", and 1.2.1 without it would be older)
    # and that of security/libssh2 (PORTEPOCH 3)
    case "$n" in nghttp2) pkgname="libnghttp2-$ver" ;; brotli) pkgname="brotli-$ver,1" ;; libssh2) pkgname="libssh2-$ver,3" ;; *) pkgname="$n-$ver" ;; esac
    summ "$n" "$ver" bundle
    return "$rc"
}

# pc_add <file.pc> <Libs|Libs.private> <-lname>...: add to that line of a .pc file the
# libraries it does not name yet (the line is added when there is none). Idempotent;
# nothing when the file is not there.
pc_add() {
    pc="$1"; field="$2"; shift 2
    [ -f "$pc" ] || return 0
    awk -v field="$field:" -v libs="$*" '
        function add(line,   n, i, t, have) {
            n = split(line, t, " "); for (i = 2; i <= n; i++) have[t[i]] = 1
            n = split(libs, t, " "); for (i = 1; i <= n; i++) if (!(t[i] in have)) line = line " " t[i]
            return line
        }
        $1 == field { $0 = add($0); found = 1 }
        { print }
        END { if (!found) print add(field) }
    ' "$pc" > "$pc.new" && mv "$pc.new" "$pc"
}

# After the builds: only static libraries, the .pc files in lib/pkgconfig, the
# *-config scripts and headers; every archive position independent.
finish() {
    # (not the links of the OpenSSL of the port, ssl_static)
    for f in "$P"/lib/*.so "$P"/lib/*.so.* "$P"/lib/*.la; do
        case "${f##*/}" in libssl.so|libcrypto.so) [ -L "$f" ] && continue ;; esac
        rm -f "$f"
    done
    if [ -d "$P/libdata/pkgconfig" ]; then
        mkdir -p "$P/lib/pkgconfig" && mv "$P"/libdata/pkgconfig/*.pc "$P/lib/pkgconfig/" 2>/dev/null
        rm -rf "$P/libdata"
    fi
    if [ -d "$P/bin" ]; then
        find "$P/bin" -type f ! -name '*-config' ! -name '*-config.orig' -delete
    fi
    rm -rf "$P/share/man" "$P/share/doc" "$P/share/info" "$P/share/gtk-doc" "$P/share/locale" "$P/share/emacs"
    # Static link lines that the .pc files, written for shared libraries, leave short
    # (tools/check-deps-links.py below finds them): libmemcached needs libhashkit
    # (libmemcached.so links it itself: every PHP build failed on hashkit_* symbols), the
    # C++ runtime, backtrace() of libexecinfo and the threads; libevent_extra needs
    # libevent_core.
    pc_add "$P/lib/pkgconfig/libmemcached.pc" Libs -lhashkit
    pc_add "$P/lib/pkgconfig/libmemcached.pc" Libs.private -lc++ -lm -lexecinfo -lpthread
    pc_add "$P/lib/pkgconfig/libevent_extra.pc" Libs.private -levent_core
    # curl-config: --libs gives the static link line, as in files/curl/build-libcurl.sh.
    if [ -f "$P/bin/curl-config" ] && [ ! -f "$P/bin/curl-config.orig" ]; then
        libs="$(pkgconf --static --libs libcurl)"
        mv "$P/bin/curl-config" "$P/bin/curl-config.orig"
        printf '%s\n' '#!/bin/sh' "# curl-config of $P: --libs gives the static link line." \
            'case "$1" in' "    --libs|--static-libs) echo \"$libs\" ;;" "    *) exec \"$P/bin/curl-config.orig\" \"\$@\" ;;" \
            'esac' > "$P/bin/curl-config"
        chmod +x "$P/bin/curl-config"
    fi
    # pkg-config for PHP builds against the tree (config-check.sh writes PKG_CONFIG
    # with it): the tree first (with ImageMagick 7 for imagick), then the base system
    # and the packages (for what the tree has not, such as GraphicsMagick), and
    # static link lines.
    mkdir -p "$P/bin"
    printf '%s\n' '#!/bin/sh' "# pkg-config of $P: the bundle first, static link lines." \
        "PKG_CONFIG_LIBDIR='$P/lib/pkgconfig:/usr/libdata/pkgconfig:/usr/local/libdata/pkgconfig:/usr/local/share/pkgconfig'" \
        'export PKG_CONFIG_LIBDIR' 'unset PKG_CONFIG_PATH' 'exec /usr/local/bin/pkgconf --static "$@"' > "$P/bin/pkg-config"
    chmod +x "$P/bin/pkg-config"
    # Position independent: the whole archive links into a shared object. Relocation
    # errors mean it is not (and it could not go into libphp.so); other errors are
    # only noted.
    : > "$res/pic.txt"; : > "$res/pic-notes.txt"
    for a in "$P"/lib/*.a; do
        if ! $CC -shared -o "$work/pic-test.so" -Wl,--whole-archive "$a" -Wl,--no-whole-archive \
                -Wl,--unresolved-symbols=ignore-all > "$work/pic-test.log" 2>&1; then
            if grep -q -i 'relocation' "$work/pic-test.log"; then
                echo "${a##*/}: not position independent: $(grep -m 1 -i relocation "$work/pic-test.log")" >> "$res/pic.txt"
            else
                echo "${a##*/}: link test failed: $(grep -m 1 -i error "$work/pic-test.log")" >> "$res/pic-notes.txt"
            fi
        fi
    done
    # Nothing may point to /usr/local outside the tree (the libraries of pkg); the
    # configuration and fonts of the system that fontconfig reads are meant.
    grep -rn '/usr/local/' "$P/lib/pkgconfig" "$P/bin" 2>/dev/null | grep -v "^$P/bin/pkg-config:" | sed "s#$P##g" |
        sed -e 's#/usr/local/etc/fonts##g' -e 's#/usr/local/share/fonts##g' -e 's#/usr/local/lib/X11/fonts##g' \
            -e 's#sysconfdir=/usr/local/etc$##' |
        grep '/usr/local/' > "$res/localbase.txt" || true
    # Every .pc names the archives of the bundle that its archives need (a short one
    # fails the PHP builds at the link only); a finding stops the tarball.
    : > "$res/links.txt"
    if ! python3 -I "$tools/azbsd-check-links.py" "$P" /usr/libdata/pkgconfig > "$res/links.log" 2>&1; then
        cp "$res/links.log" "$res/links.txt"
    fi
}

# After the build of the library of --lib, in the stage R (what its build installed for
# S): only shared libraries in lib/ (with their .pc files, the cmake files), the
# *-config scripts and the headers; its static and libtool archives, programs, sbin,
# manual and info pages, documents and translations are removed, nothing else; its .pc
# files from lib/pkgconfig into libdata/pkgconfig, where the framework moves those of a
# port (fixup-lib-pkgconfig of bsd.port.mk), so that its manifest names the paths of its
# package. No pkg-config wrapper (the ports that need one write it, aZ 26.11.2026). Then
# the checks of its files (azbsd-results/shared.txt: every library with SONAME, size,
# DT_NEEDED and run path; a finding goes to shared-bad.txt and fails the build): every
# library has a SONAME and RELRO, no run path but S/lib (libtool may add that one,
# where the hints of ldconfig find it anyway), every DT_NEEDED resolves (ldd, its own
# libraries by the stage: LD_LIBRARY_PATH) from its own, from those of the packages of
# the libraries of its needs line (their manifests: so-needs.txt) or from the base
# system (/lib, /usr/lib), never from another library of S/lib or the static tree;
# libssh2, libzip and libevent_openssl take libssl and libcrypto of security/openssl,
# libzip the libzstd of archivers/zstd (ports_so), gd the libimagequant of
# graphics/libimagequant, and of S/lib what those load themselves (so-ports-need.txt),
# when the library does not need it itself (DT_NEEDED); its .pc files and *-config
# scripts name neither the static tree nor the stage or the work of the build.
finish_so() {
    fs_n="$1"
    (cd "$R" && find . ! -type d) | sed 's#^\./##' | LC_ALL=C sort > "$work/so-own"
    while read -r p; do
        case "$p" in
            lib/*.a | lib/*.la) rm -f "${R:?}/${p:?}" ;;
            bin/*/*) ;;
            bin/*-config) ;;
            bin/* | sbin/* | share/man/* | man/* | share/info/* | share/gtk-doc/* | share/locale/* | share/emacs/* | share/doc/*)
                rm -f "${R:?}/${p:?}" ;;
        esac
    done < "$work/so-own"
    if [ -d "$R/lib/pkgconfig" ]; then
        mkdir -p "$R/libdata/pkgconfig" || return 1
        for pc in "$R"/lib/pkgconfig/*; do
            [ -e "$pc" ] || [ -L "$pc" ] || continue
            mv -f "$pc" "$R/libdata/pkgconfig/" || echo "${pc##*/}: not moved into libdata/pkgconfig" >> "$res/shared-bad.txt"
        done
    fi
    find "$R" -mindepth 1 -depth -type d -empty -delete 2> /dev/null
    : > "$res/shared.txt"
    # the SONAMEs of the libraries of its needs line, and of theirs (the manifests of their
    # packages, installed in S)
    for x in $(needs_closure "$fs_n"); do
        awk '$1 == "soname" && $3 != "-" { print $3 }' "$ifa/$x.txt" 2> /dev/null
    done | LC_ALL=C sort -u > "$work/so-needs.txt"
    # what the libraries of the ports allowed below load themselves, by their ldd: the
    # libcrypto of security/openssl links the brotli of archivers/brotli and the libzstd of
    # archivers/zstd (its enable-brotli and enable-zstd), which ldd lists for every library
    # on it (build-jail.yml 49071878720: libevent_openssl, libssh2 and libzip failed on
    # libbrotlienc.so.1 of /usr/local, 13.12.2026)
    for pl in "$O/lib/libssl.so" "$O/lib/libcrypto.so" "$L/lib/libzstd.so"; do
        if [ -e "$pl" ]; then ldd "$pl" 2> /dev/null; fi
    done | awk '$2 == "=>" && $3 ~ /^\// { print $3 }' | LC_ALL=C sort -u > "$work/so-ports-need.txt"
    for f in "$R"/lib/*.so "$R"/lib/*.so.*; do
        [ -f "$f" ] && [ ! -L "$f" ] || continue
        b="${f##*/}"
        readelf -d "$f" > "$work/so-dyn.txt" 2>&1
        # the value texts, which the readelf of binutils and that of the ELF Tool Chain both print
        sn="$(sed -n 's/.*[Ll]ibrary soname: \[\(.*\)\].*/\1/p' "$work/so-dyn.txt")"
        need="$(sed -n 's/.*[Ss]hared library: \[\(.*\)\].*/\1/p' "$work/so-dyn.txt" | tr '\n' ' ' | sed 's/ *$//')"
        rp="$(sed -n 's/.*[Ll]ibrary r[a-z]*path: \[\(.*\)\].*/\1/p' "$work/so-dyn.txt" | tr '\n' ':' | sed 's/:*$//')"
        # the compiler, by .comment (GCC first: the crt files of the base system in
        # every library carry clang's); a library of GCC leaves no NEEDED libgcc_s
        readelf -p .comment "$f" > "$work/so-cmt.txt" 2>/dev/null
        cmt="$(grep -o 'GCC: ([^)]*) [0-9.]*' "$work/so-cmt.txt" | head -n 1)"
        [ -n "$cmt" ] || cmt="$(grep -o 'clang version [0-9.]*' "$work/so-cmt.txt" | head -n 1)"
        printf '%s: SONAME %s, %s KB, NEEDED %s%s%s\n' "$b" "${sn:-none}" "$(du -Ak "$f" | cut -f1)" "${need:-none}" \
            "${rp:+, run path $rp}" "${cmt:+, $cmt}" >> "$res/shared.txt"
        # (a C++ library of the base clang needs the libgcc_s of the base system, its
        # unwinder: ICU, libheif, libde265, libmemcached; one of GCC would need that of GCC)
        case "$cmt" in GCC:*)
            case " $need " in *" libgcc_s.so"*) echo "$b: of GCC, NEEDED libgcc_s (built without -static-libgcc)" >> "$res/shared-bad.txt" ;; esac ;;
        esac
        [ -n "$sn" ] || echo "$b: no SONAME" >> "$res/shared-bad.txt"
        # no run path but S/lib (libtool adds its own -rpath of a library of S: twice is fine)
        for part in $(printf '%s\n' "$rp" | tr ':' ' '); do
            [ "$part" = "$S/lib" ] || echo "$b: run path $part (none belongs there but $S/lib: $rp)" >> "$res/shared-bad.txt"
        done
        readelf -l "$f" | grep -q GNU_RELRO || echo "$b: no RELRO" >> "$res/shared-bad.txt"
        LD_LIBRARY_PATH="$R/lib" ldd "$f" > "$work/so-ldd.txt" 2>&1 || echo "$b: ldd failed: $(head -n 1 "$work/so-ldd.txt")" >> "$res/shared-bad.txt"
        awk '$2 == "=>" { print $1, $3 }' "$work/so-ldd.txt" | while read -r l lp; do
            case "$lp" in
                "$R"/lib/*) ;;
                "$P"/*) echo "$b: $l of the static tree ($lp)" ;;
                # libgd takes libimagequant of graphics/libimagequant (LIQ, aZ 11.11.2026)
                "$L"/lib/libimagequant.so.*) case "$b" in libgd.so*) ;; *) echo "$b: $l of $L ($lp)" ;; esac ;;
                # the OpenSSL of security/openssl and the libzstd of archivers/zstd (ports_so, 12.12.2026)
                "$O"/lib/libssl.so.*|"$O"/lib/libcrypto.so.*|"$L"/lib/libzstd.so.*) ;;
                # a library of its needs line (its package), or what the ports above load
                # (so-ports-need.txt) when the library does not need it itself
                "$S"/lib/*|"$L"/*)
                    if ! grep -qxF "$l" "$work/so-needs.txt"; then
                        case " $need " in
                            *" $l "*) echo "$b: $l of $lp, no library of its needs line ($(needs_closure "$fs_n" | sed 's/^$/none/'))" ;;
                            *) grep -qxF "$lp" "$work/so-ports-need.txt" || echo "$b: $l of $lp, no library of its needs line" ;;
                        esac
                    fi ;;
                # no library of ours on the OpenSSL of the base system (aZ, 12.12.2026 23:23: «линкуй
                # весь ссл на наш порт openssl, а не на базу»): that of security/openssl, ports_of
                /lib/libssl.so*|/lib/libcrypto.so*|/usr/lib/libssl.so*|/usr/lib/libcrypto.so*)
                    echo "$b: $l of the base system ($lp), not that of security/openssl (ports_of: ssl, USES=ssl of its port)" ;;
                /lib/*|/usr/lib/*) ;;
                *) echo "$b: $l not found in its stage, $S/lib or the base system (${lp:-?})" ;;
            esac
        done >> "$res/shared-bad.txt"
        case "$b" in
            libcurl.so.*|libzip.so.*|libssh2.so.*|libevent_openssl*.so.*)
                # libzip needs only libcrypto (its AES), the others both: those of security/openssl
                case "$b" in libzip.so.*) ssl="libcrypto" ;; *) ssl="libssl libcrypto" ;; esac
                for l in $ssl; do
                    lp="$(awk -v l="$l" 'index($1, l ".so") == 1 && $2 == "=>" { print $3 }' "$work/so-ldd.txt")"
                    case "$lp" in "$O"/lib/*) ;; *) echo "$b: $l not of security/openssl, $O/lib (${lp:-not linked})" >> "$res/shared-bad.txt" ;; esac
                done ;;
        esac
    done
    [ -s "$res/shared.txt" ] || echo "no shared library of $fs_n in $R/lib" >> "$res/shared-bad.txt"
    # a library of AZBSD_GCC_SO is one of GCC, one of AZBSD_CC_BASE of the clang of
    # the base system alone (its crt files are of it in every library): neither another
    # clang nor GCC. The file of the link lib<name>.so (lib<name> without a lib of the name
    # and its -: libffi, c-ares; libyaml-0.so.2; freetype2 libfreetype.so, oniguruma libonig.so)
    so_link() {
        case "$1" in
            freetype2) echo libfreetype.so ;;
            oniguruma) echo libonig.so ;;
            *) echo "lib$(printf '%s' "${1#lib}" | tr -d -).so" ;;
        esac
    }
    case " $gcc_so " in
        *" $fs_n "*)
            f="$(realpath "$R/lib/$(so_link "$fs_n")" 2>/dev/null)"
            if [ -f "$f" ]; then
                readelf -p .comment "$f" 2>/dev/null | grep -q 'GCC:' ||
                    echo "${f##*/}: of AZBSD_GCC_SO, but its .comment names no GCC" >> "$res/shared-bad.txt"
            else
                echo "$fs_n of AZBSD_GCC_SO: no $R/lib/$(so_link "$fs_n"), its compiler not checked"
            fi ;;
    esac
    case " $cc_base " in
        *" $fs_n "*)
            f="$(realpath "$R/lib/$(so_link "$fs_n")" 2>/dev/null)"
            if [ -f "$f" ]; then
                o="$(readelf -p .comment "$f" 2>/dev/null | grep -o -E 'GCC: \([^)]*\) [0-9.]+|clang version [0-9.]+' | sort -u)"
                b="$(/usr/bin/cc --version 2>/dev/null | grep -o -E 'clang version [0-9.]+' | head -n 1)"
                [ "$o" = "$b" ] ||
                    echo "${f##*/}: of AZBSD_CC_BASE, but its .comment names $(printf '%s' "$o" | tr '\n' ';') (the cc of the base system: ${b:-?})" >> "$res/shared-bad.txt"
            else
                echo "$fs_n of AZBSD_CC_BASE: no $R/lib/$(so_link "$fs_n"), its compiler not checked"
            fi ;;
    esac
    # its .pc files and *-config scripts: nothing of the static tree, of the stage or of the
    # work of the build
    for f in "$R"/libdata/pkgconfig/*.pc "$R"/lib/pkgconfig/*.pc "$R"/bin/*-config; do
        [ -f "$f" ] || continue
        grep -n "$P" "$f" | sed "s#^#${f##*/}: the static tree: #" >> "$res/shared-bad.txt"
        grep -n -e "$stage" -e "${AZBSD_WORK:-/var/tmp/azbsd-work}" "$f" | sed "s#^#${f##*/}: the stage or the work of the build: #" >> "$res/shared-bad.txt"
    done
}

# The interface of each library (aZ, 12.11.2026), for the builder: a port that needs a
# library takes into its azbsd_hash the interfaces of the libraries it uses and of
# those these need (azbsd-interface.sh of the builder), not the hash of their
# ports, so that a fix inside a library (the same headers, .pc files and SONAMEs)
# builds again only its port, as FreeBSD and Debian do not build again the dependents
# of a shared library for such a fix. Made from what the build installed, nothing
# guessed: --static, the files of a library are those whose status changed after the
# stamp of its build, in its tree (find -cnewer: the time of the change of an inode,
# which no install keeps from the source, as CMake and meson keep the time of the
# modification; every file of the tree read before the stamp, see stamp); a file a
# later library writes again is that one's; the .pc files finish moves from
# libdata/pkgconfig and curl-config.orig of finish with their files; --lib, the files of
# the stage after finish_so (lib_own), those of the libraries it needs by the manifests of
# their packages. The manifest of a library, <name>.txt, in share/azbsd/interface/ of
# its package (--lib, under S; that of fontconfig, in x11-fonts/fontconfig, has a prefix
# line) or in static/share/azbsd/interface/ of the package azbsd (--static:
# its paths are static/...):
#   library <name>
#   version <version>       the release built (of the take line, the port or the bundle)
#   options <SHA-256>       its build functions of the mode: b_ (--static) or s_ (--lib)
#                           here, lib_ of files/curl/build-libcurl.sh for the static
#                           bundled curl (curl: build_curl, curl_features), ssh2_algos
#                           of it for the shared libssh2; without comments
#   requires <name>         a library it needs: the NEEDED of its shared libraries, the
#                           Requires and -l of its .pc files, the headers of another
#                           that its headers include (--lib: one outside its needs line
#                           and theirs is a finding)
#   file <path> <SHA-256>   its headers, .pc files, *-config scripts, cmake and other files
#   link <path> <target>    its symbolic links
#   soname <path> <SONAME>  its shared libraries (their SONAME, not their code)
#   archive <path> <SHA-256>  its static archives (their code counts only for a port that
#                           links them into its package, AZBSD_STATIC_LIBS)
# (paths relative to S, --lib, or to the directory above the static tree, --static), and
# with --static common.txt: the files of the static tree of no library
# (static/bin/pkg-config). azbsd-results/interface.txt: what each library has.
# ifa: the manifests of the installed packages of the libraries (--lib: those of its
# needs, whose files the checks take for theirs); ifd: where interfaces writes (--lib: the
# stage)
if [ "$mode" = static ]; then
    ifa="$A/share/azbsd/interface"; ifd="$P/share/azbsd/interface"
else
    ifa="$S/share/azbsd/interface"; ifd="$R/share/azbsd/interface"
fi
# ipath <owner> <path>: the file of a path of the manifests: --lib, those of its library in
# the stage, the others in S; --static, under A
ipath() {
    if [ "$mode" = lib ]; then
        if [ "$1" = "$lib" ]; then printf '%s/%s\n' "$R" "$2"; else printf '%s/%s\n' "$S" "$2"; fi
    else
        printf '%s/%s\n' "$A" "$2"
    fi
}
# stamp <file> <tree>: the stamp of a build, once every file and link of the tree that
# owned looks at again was read (find -ls: lstat). tmpfs (the work directory of a jail of
# ours) sets the change time of a node when it is next read or written, not when it
# changed: a file pkg add renames into place (a directory that was there already) kept
# it pending, and the find of owned, after the stamp, gave it the time of that find and
# so to the build of the library (27.11.2026: the files of svtav1 and libde265 for
# libheif, of libxml2 for libxslt, of libiconv for APR); UFS and ZFS set it at the rename
stamp() {
    find "$2" -ls > /dev/null 2>&1 || :
    : > "$1"
}
# owned <name> <version>: the files the build of a library installed in the static tree
# (--static: but its LICENSES/ and manifests), "<name> <path>" into $work/owners.txt, and
# its version into $work/ifver.txt (after its builds; prc, st_s and st_d are those of
# build_one or build_bundle). --lib: its version only; its files are those of the stage
# after finish_so (lib_own, below)
owned() {
    if [ "$prc" = 0 ] && [ "$st_s" != - ] && [ -f "$work/stamp-$1" ]; then
        find "$P" \( -path "$P/LICENSES" -o -path "$P/share/azbsd/interface" \) -prune -o \
            -cnewer "$work/stamp-$1" ! -type d -print | sed -e "s#^$A/##" -e "s#^#$1 #" >> "$work/owners.txt"
    fi
    echo "$1 ${2:-?}" >> "$work/ifver.txt"
}
# lib_own <name>: the files of the library of --lib, those of the stage (paths relative to S)
# but its licences (share/licenses/) and what this script writes there itself
# (share/azbsd/: its manifest and VERSIONS), "<name> <path>" into $work/owners.txt after the
# files of the libraries it needs (their manifests, owners-seed.txt)
lib_own() {
    cp "$work/owners-seed.txt" "$work/owners.txt" || return 1
    [ -d "$R" ] || return 0
    (cd "$R" && find . ! -type d) | sed 's#^\./##' | grep -v -e '^share/licenses/' -e '^share/azbsd/' |
        LC_ALL=C sort | sed "s#^#$1 #" >> "$work/owners.txt"
}
# fn_text <file> <function>...: the lines of those shell functions of a file, without
# their comment lines
fn_text() {
    _ff="$1"; shift
    [ -f "$_ff" ] || return 0
    awk -v names=" $* " '
        !inf && /^[A-Za-z_][A-Za-z0-9_]*\(\) *\{/ {
            fn = substr($0, 1, index($0, "(") - 1)
            if (index(names, " " fn " ") == 0) next
            print
            t = $0; sub(/\{[ \t]+#.*$/, "{", t)
            if (t !~ /\}[ \t]*$/) inf = 1
            next
        }
        inf { if ($0 !~ /^[ \t]*#/) print; if ($0 ~ /^\}/) inf = 0 }' "$_ff"
}
# if_entry <owner> <path>: the manifest line of a file (ipath; a shared library with its
# NEEDED into $il/needs)
if_entry() {
    _f="$(ipath "$1" "$2")"
    if [ -L "$_f" ]; then
        echo "$1 link $2 $(readlink "$_f")"
        return 0
    fi
    case "$2" in
        lib/*.so | lib/*.so.*)
            if readelf -d "$_f" > "$il/dyn" 2> /dev/null; then
                _sn="$(sed -n 's/.*[Ll]ibrary soname: \[\(.*\)\].*/\1/p' "$il/dyn")"
                echo "$1 soname $2 ${_sn:--}"
                echo "$1 ${_sn:--} $(sed -n 's/.*[Ss]hared library: \[\(.*\)\].*/\1/p' "$il/dyn" | tr '\n' ' ')" >> "$il/needs"
                return 0
            fi ;;
        *.a) echo "$1 archive $2 $(sha256 -q "$_f")"; return 0 ;;
    esac
    echo "$1 file $2 $(sha256 -q "$_f")"
}
# lib_options <name>: the hash of its build functions of the mode (see above)
lib_options() {
    _id="$(printf '%s' "$1" | tr - _)"
    if [ "$mode" = static ]; then
        fn_text "$tools/azbsd-build.sh" "b_$_id"
        if [ "$(port_of "$1")" = bundle ]; then
            # shellcheck disable=SC2046
            fn_text "$files/curl/build-libcurl.sh" "lib_$_id" $( [ "$1" = curl ] && echo build_curl curl_features )
        fi
    else
        fn_text "$tools/azbsd-build.sh" "s_$_id"
        if [ "$1" = libssh2 ]; then grep '^ssh2_algos=' "$files/curl/build-libcurl.sh"; fi
    fi | sha256
}
# interfaces <directory> <name>...: the manifests of these libraries into the directory
# (ifd), and with --static common.txt; never the manifests of the packages (ifa)
interfaces() {
    ifo="$1"; shift
    il="$work/if"
    rm -rf "$il" && mkdir -p "$il" || { echo "azbsd-build: cannot make $il" >&2; return 1; }
    if [ "$ifo" != "$ifa" ]; then rm -rf "$ifo"; fi
    mkdir -p "$ifo" || { echo "azbsd-build: cannot make $ifo" >&2; return 1; }
    : > "$il/needs"
    # the owner of each path now (the last library that wrote it); --static, the .pc files
    # by their paths after finish, which moves them into lib/pkgconfig (--lib: libdata/pkgconfig,
    # as the packages have them, finish_so)
    awk -v m="$mode" '{ p = $2
           if (m == "static" && p ~ /^libdata\/pkgconfig\//) sub(/^libdata/, "lib", p)
           else if (m == "static" && p ~ /^static\/libdata\/pkgconfig\//) sub(/^static\/libdata/, "static/lib", p)
           o[p] = $1 }
         END { for (p in o) { print p, o[p]; if (!((p ".orig") in o)) print p ".orig", o[p] } }' "$work/owners.txt" |
        while read -r p o; do
            _ip="$(ipath "$o" "$p")"
            if [ -e "$_ip" ] || [ -L "$_ip" ]; then echo "$p $o"; fi
        done | LC_ALL=C sort -u > "$il/own"
    while read -r p o; do if_entry "$o" "$p"; done < "$il/own" > "$il/entries"
    # what each library needs: by the NEEDED of its shared libraries, its .pc files
    # (Requires, Requires.private, -l of Libs and Libs.private: a .pc or a library of
    # the same tree) and the #include lines of its headers (<x>: include/x of its tree,
    # "x" also next to the header; a/b.h else a file .../a/b.h of the include/ of its
    # tree, as libxml/tree.h of include/libxml2)
    awk 'NR == FNR { if ($2 != "-") son[$2] = $1; next }
         { for (i = 3; i <= NF; i++) if (($i in son) && son[$i] != $1) print $1, son[$i] }' "$il/needs" "$il/needs" > "$il/req"
    awk '$1 ~ /\.pc$/ || $1 ~ /^(static\/)?include\// { print }' "$il/own" |
        awk -v A="$A" -v R="$R" -v S="$S" -v lib="$lib" -v m="$mode" 'NR == FNR { own[$1] = $2
                if ($1 ~ /^(static\/)?include\/.*\/.*\//) { n = split($1, w, "/"); k = (w[1] == "static" ? "s" : "i") "|" w[n - 1] "/" w[n]; if (!(k in own2)) own2[k] = $1 }
                next }
            {
                p = $1; o = $2; f = (m == "lib" ? (o == lib ? R : S) : A) "/" p; d = p; sub(/\/[^\/]*$/, "", d)
                if (p ~ /\.pc$/) {
                    # the libraries of a .pc of libdata/pkgconfig are in lib/
                    ld = d; sub(/\/pkgconfig$/, "", ld); sub(/libdata$/, "lib", ld)
                    while ((getline l < f) > 0) {
                        if (l ~ /^Requires(\.private)?:/) {
                            sub(/^[^:]*:/, "", l); n = split(l, t, /[ ,\t]+/)
                            for (i = 1; i <= n; i++) {
                                if (t[i] == "" || t[i] ~ /^[<>=!]/ || t[i] ~ /^[0-9]/) continue
                                q = d "/" t[i] ".pc"; if ((q in own) && own[q] != o) print o, own[q]
                            }
                        } else if (l ~ /^Libs(\.private)?:/) {
                            n = split(l, t, /[ \t]+/)
                            for (i = 1; i <= n; i++) if (t[i] ~ /^-l./) {
                                q = ld "/lib" substr(t[i], 3) ".so"; r = ld "/lib" substr(t[i], 3) ".a"
                                if ((q in own) && own[q] != o) print o, own[q]
                                else if ((r in own) && own[r] != o) print o, own[r]
                            }
                        }
                    }
                    close(f); next
                }
                root = (p ~ /^static\//) ? "static/include" : "include"
                while ((getline l < f) > 0) {
                    if (l !~ /^[ \t]*#[ \t]*include[ \t]*[<"]/) continue
                    sub(/^[ \t]*#[ \t]*include[ \t]*/, "", l)
                    e = (substr(l, 1, 1) == "<") ? ">" : "\""; q = substr(l, 1, 1); l = substr(l, 2)
                    k = index(l, e); if (k < 2) continue
                    x = substr(l, 1, k - 1); c = ""
                    if (q == "\"" && ((d "/" x) in own)) c = d "/" x
                    else if ((root "/" x) in own) c = root "/" x
                    else if (index(x, "/")) { n = split(x, w, "/"); kk = (root == "include" ? "i" : "s") "|" w[n - 1] "/" w[n]; if (kk in own2) c = own2[kk] }
                    if (c != "" && own[c] != o) print o, own[c]
                }
                close(f)
            }' "$il/own" - >> "$il/req"
    # a manifest a library, in the order given (the version: its last build)
    for _n in "$@"; do
        awk -v n="$_n" '$2 == n' "$il/own" | grep -q . || continue
        {
            echo "library $_n"
            echo "version $(awk -v n="$_n" '$1 == n { v = $2 } END { print (v == "" ? "?" : v) }' "$work/ifver.txt")"
            lib_options "$_n" | sed 's/^/options /'
            awk -v n="$_n" '$1 == n { print "requires", $2 }' "$il/req" | LC_ALL=C sort -u
            awk -v n="$_n" '$1 == n { $1 = ""; sub(/^ /, ""); print }' "$il/entries" | LC_ALL=C sort -k 2,2
        } > "$ifo/$_n.txt"
    done
    if [ "$mode" = static ]; then
        # the files of the static tree of no library
        find "$P" \( -path "$P/LICENSES" -o -path "$P/share/doc" -o -path "$ifo" \) -prune -o \
            ! -type d -print | sed "s#^$A/##" | LC_ALL=C sort > "$il/all"
        {
            echo "library common"
            awk 'NR == FNR { own[$1] = 1; next } !($1 in own)' "$il/own" "$il/all" |
                while read -r p; do if_entry - "$p"; done | sed 's/^- //' | LC_ALL=C sort -k 2,2
        } > "$ifo/common.txt"
    fi
    {
        echo "The interfaces of the libraries ($ifo): files, links, shared"
        echo "libraries, archives, what each needs$( [ "$mode" = static ] && echo '; the files of no library in common.txt')"
        for m in "$ifo"/*.txt; do
            [ -f "$m" ] || continue
            awk -v b="${m##*/}" '$1 == "library" { n = $2 } $1 == "version" { v = $2 } $1 == "requires" { r = r " " $2 }
                $1 == "file" { f++ } $1 == "link" { l++ } $1 == "soname" { s = s " " $3 } $1 == "archive" { a++ }
                END { printf "%-14s %-10s %4d files, %3d links, %2d archives; SONAME%s; requires%s\n", n, v, f, l, a,
                      (s == "" ? " none" : s), (r == "" ? " none" : r) }' "$m"
        done
        if [ -f "$ifo/common.txt" ]; then
            echo "common: $(grep -c -v '^library ' "$ifo/common.txt") files: $(grep -v '^library ' "$ifo/common.txt" | awk '{ print $2 }' | tr '\n' ' ')"
        fi
    } > "$res/interface.txt"
}

# manifest: VERSIONS of the libraries built (the table of built.txt), of the static
# tree into share/doc/azbsd/VERSIONS of the directory above it (its first line as before:
# the fork reads it), of the library of --lib into share/azbsd/versions/<name>.txt of the
# stage (the same lines of the table: mc-build.sh reads those of its libraries; not under
# share/doc, which azbsd-no-docs of Mk/bsd.overlay.mk takes out of every package)
manifest() {
    if [ "$mode" = lib ]; then
        vf="$R/share/azbsd/versions/$lib.txt"
        case " $gcc_so " in
            *" $lib "*) cc_note="GCC of the packages (lib-bench.sh: at least 2% faster with it)" ;;
            *) case " $cc_base " in
                   *" $lib "*) cc_note="the cc of the base system (AZBSD_CC_BASE)" ;;
                   *) cc_note="the clang of the port (devel/llvm<N>, AZBSD_CC of Mk/bsd.overlay.mk)" ;;
               esac ;;
        esac
    else
        vf="$A/share/doc/azbsd/VERSIONS"
    fi
    {
        if [ "$mode" = lib ]; then
            echo "$lib of azbsd (${AZBSD_LIB_PKGBASE:-$lib}) for FreeBSD $major (amd64, $cputype), built $(date '+%Y-%m-%d %H:%M %Z') on $(uname -sr)"
            echo "freebsd-ports $ports_commit; the shared library in $S; CFLAGS: $CFLAGS"
        else
            echo "azbsd libraries for FreeBSD $major (amd64, $cputype), built $(date '+%Y-%m-%d %H:%M %Z') on $(uname -sr)"
            echo "freebsd-ports $ports_commit; static libraries in $P; CFLAGS: $CFLAGS"
        fi
        echo
        while read -r n pkgname port; do
            printf '%-14s %-28s %-24s %s\n' "$n" "$pkgname" "$port" "$(awk -v n="$n" '$1 == "lib" && $2 == n { print $4 }' "$conf")"
            if [ "$port" = bundle ]; then
                if [ "$n" = curl ]; then
                    awk '!/^#/ && NF >= 4 { u = $3; s = $4 } END { n = split(u, p, "/"); print "    " p[n] " sha256 " s }' "$files/curl.conf"
                else
                    awk -v n="$n" '$1 == n { print "    " $4 " sha256 " $3 }' "$work/curl-src/deps/VERSIONS"
                fi
                continue
            fi
            t="$(take_of "$n")"
            if [ -n "$t" ]; then
                # shellcheck disable=SC2086
                set -- $t
                echo "    ${2##*/} sha256 $3 (upstream release $1, ahead of the port: take line of deps.conf)"
                if [ -d "$files/deps/$n-$1" ]; then
                    np="$(ls "$files/deps/$n-$1" | grep -c '^patch-')"
                    [ "$np" -gt 0 ] && echo "    $np patches of the port, brought up to $1 (files/deps/$n-$1)"
                else
                    np="$(ls "$ports/$port/files" 2>/dev/null | grep -c '^patch-')"
                    [ "$np" -gt 0 ] && echo "    $np patches of the port"
                fi
                continue
            fi
            sed -n 's/^SHA256 (\(.*\)) = \(.*\)/    \1 sha256 \2/p' "$ports/$port/distinfo"
            np="$(ls "$ports/$port/files" 2>/dev/null | grep -c '^patch-')"
            [ "$np" -gt 0 ] && echo "    $np patches of the port"
        done < "$res/built.txt"
        echo
        if [ "$mode" = lib ]; then
            echo "The shared library of $lib in $S (lib/, include/, libdata/pkgconfig/ and the *-config scripts),"
            echo "for the packages: built from the patched source of its port with the options of its static"
            echo "build, without a run path (the hints of ldconfig), against the packages of the libraries it needs"
            echo "($(needs_closure "$lib" | sed 's/^$/none/'))$(ports_note "$lib"); with $cc_note; SONAME,"
            echo "DT_NEEDED, run path and compiler of each:"
            sed 's/^/    /' "$res/shared.txt" 2>/dev/null
        else
            echo "curl above: the static libcurl.a in $P for the builds of PHP, with only what PHP needs. The package"
            echo "curl (the port ftp/curl of azsupport/ports): bin/curl and lib/libcurl.so.4 of /usr/local, a build of its own of the same"
            echo "release with the options of the port ftp/curl, against the shared libraries of $S."
            echo
            echo "The OpenSSL of the static tree: that of security/openssl ($(sed -n 's/^Version: *//p' "$P/lib/pkgconfig/openssl.pc" 2>/dev/null)),"
            echo "include/openssl, lib/libssl.so and lib/libcrypto.so links to it: PHP built against the tree links"
            echo "$(for l in libssl libcrypto; do printf '%s ' "$(readlink "$P/lib/$l.so" 2>/dev/null | sed 's#.*/##')"; done)of the package openssl."
            echo
            echo "The shared libraries of $S: the packages of the ports of their origins ($(for l in $(libs_of_kind shared); do printf ' %s' "$(port_of "$l")"; done); each with share/azbsd/versions/<name>.txt) and fontconfig (x11-fonts/fontconfig)."
        fi
    } > "$res/VERSIONS"
    mkdir -p "${vf%/*}"
    cp "$res/VERSIONS" "$vf"
}

mkdir -p "$res" "$work"
cpu_model="$(sysctl -n hw.model 2>/dev/null)"

# report: the summary and what went wrong, to the screen (the log of the port)
report() {
    echo "== $res/summary.txt"
    cat "$res/summary.txt"
    for f in "$res"/*.tail "$res/shared-bad.txt" "$res/pic.txt" "$res/links.txt" "$res/bins-bad.txt"; do
        [ -s "$f" ] || continue
        echo "== $f"
        cat "$f"
    done
}

# --fetch [<name>...]: the distfiles of the official ports of these libraries (default:
# those of the kind static, which --static builds), by their own make fetch into
# AZBSD_DISTDIR (checked against their distinfo when make patch extracts them), so
# that the build needs no network: the post-fetch of the ports. Not those of a library
# with a take line, nor of the bundled curl: their release files are distfiles of the
# ports that build them.
if [ "$mode" = fetch ]; then
    ports_check || exit 1
    # shellcheck disable=SC2046
    [ $# -gt 0 ] || set -- $(libs_of_kind static)
    for n in "$@"; do
        [ -n "$(port_of "$n")" ] || { echo "azbsd-build: $n is not in $conf" >&2; exit 2; }
    done
    rc=0
    for n in "$@"; do
        port="$(port_of "$n")"
        if [ "$port" = bundle ]; then
            echo "azbsd-build: $n: nothing fetched: a library of the bundled curl, its release file is a distfile of its port"
            continue
        fi
        if [ -n "$(take_of "$n")" ]; then
            echo "azbsd-build: $n: not fetched from $port: the release of its take line is a distfile of its port"
            continue
        fi
        say "fetch $n ($port)"
        pmake "$port" fetch || { echo "azbsd-build: $n: make fetch of $port failed" >&2; rc=1; }
    done
    exit "$rc"
fi

if [ "$mode" = static ]; then
    for n in "$@"; do
        [ -n "$(port_of "$n")" ] || { echo "azbsd-build: $n is not in $conf" >&2; exit 2; }
        has_kind "$n" static || { echo "azbsd-build: $n is not of the kind static in $conf: not in the static tree" >&2; exit 2; }
    done
fi
if [ "$mode" = static ] && [ $# -eq 0 ]; then
    # shellcheck disable=SC2046
    set -- $(libs_of_kind static)
    # a full build starts from an empty tree; never one with files of a package
    # (the packages of the libraries, ImageMagick7 and the PHP packages put files into it) or the PHP
    # builds of a server (phpXY directories, bin/phpXY); a tree left by an
    # unfinished build of this script (its mark .az-build) is removed
    if [ -n "$(ls -A "$A" 2>/dev/null | head -n 1)" ]; then
        owners="$(pkg query -a '%n %Fp' 2>/dev/null | awk -v a="$A/" 'index($2, a) == 1 { print $1 }' | sort -u | tr '\n' ' ')"
        if [ -n "$owners" ]; then
            echo "azbsd-build: $A has files of the packages $owners: build on a machine or in a jail without them" >&2
            exit 2
        fi
        if [ -n "$(ls -d "$A"/php* "$A"/bin/php* "$A"/etc/php* "$P"/php* "$P"/bin/php* "$P"/etc/php* 2>/dev/null | head -n 1)" ]; then
            echo "azbsd-build: $A has PHP builds in it; build into an empty directory (AZBSD_STATIC=.../static)" >&2
            exit 2
        fi
        if [ ! -f "$A/.az-build" ]; then
            echo "azbsd-build: $A has files of no package and no mark of an unfinished build of this script ($A/.az-build): not removed; remove it yourself if they are not needed" >&2
            exit 2
        fi
        echo "azbsd-build: $A was left by an unfinished build of this script ($(cat "$A/.az-build")): removed"
        rm -rf "$A"
    fi
    mkdir -p "$A" && date '+%Y-%m-%d %H:%M:%S %Z' > "$A/.az-build" || { echo "azbsd-build: cannot write $A" >&2; exit 2; }
    rm -f "$res"/*.tail "$res/bins-bad.txt"
    : > "$res/summary.txt"; : > "$res/built.txt"
    printf 'flags:    %s\ncpu:      %s\n' "$CFLAGS" "${cpu_model:-?}" >> "$res/summary.txt"
    : > "$work/owners.txt"; : > "$work/ifver.txt"
elif [ "$mode" = static ]; then
    # some libraries again: the files and versions of the others from their manifests
    : > "$work/owners.txt"; : > "$work/ifver.txt"
    for m in "$ifd"/*.txt; do
        [ -f "$m" ] || continue
        awk -v v="$work/ifver.txt" '$1 == "library" { n = $2 } $1 == "version" { print n, $2 >> v }
            n != "common" && ($1 == "file" || $1 == "link" || $1 == "soname" || $1 == "archive") { print n, $2 }' "$m" >> "$work/owners.txt"
    done
else
    # --lib <name>: a library of the kind shared, with the lines and files its port gives
    [ -n "$(port_of "$lib")" ] || { echo "azbsd-build: $lib is not a library of $conf" >&2; exit 2; }
    if ! has_kind "$lib" shared; then
        echo "azbsd-build: $lib is not of the kind shared in $conf ($(awk -v n="$lib" '$1 == "lib" && $2 == n { print $4 }' "$conf")): no port of its own; the shared curl is the package curl (ftp/curl), the shared fontconfig the package fontconfig (x11-fonts/fontconfig)" >&2
        exit 2
    fi
    c_want="$(conf_lines_of "$lib")"
    f_want="$(lib_files_of "$lib")"
    if [ "${AZBSD_LIB_CONF:-}" != "$c_want" ] || [ "${AZBSD_LIB_FILES:-}" != "$f_want" ]; then
        echo "azbsd-build: the port $(port_of "$lib") of $lib does not have the lines and files of its library now: make the ports again (azbsd-lib-ports.sh --write <official tree>, next to this script)" >&2
        printf '  AZBSD_LIB_CONF of the port:  %s\n  its lines of the confs:          %s\n' "${AZBSD_LIB_CONF:-(none)}" "${c_want:-(none)}" >&2
        printf '  AZBSD_LIB_FILES of the port: %s\n  its files of %s: %s\n' "${AZBSD_LIB_FILES:-(none)}" "$files" "${f_want:-(none)}" >&2
        exit 2
    fi
    # never with its own package installed (its manifest): the build would find its
    # headers and libraries before those of its source. A package of the same name that is
    # not ours (an official one a build tool needs) is said: nothing of S is written here
    if [ -f "$ifa/$lib.txt" ]; then
        echo "azbsd-build: $lib is installed in $S ($ifa/$lib.txt, its package): build it where it is not (the chroot or jail of its port)" >&2
        exit 2
    fi
    if [ -n "${AZBSD_LIB_PKGBASE:-}" ] && command -v pkg > /dev/null 2>&1 && pkg info -e "$AZBSD_LIB_PKGBASE"; then
        say "$lib: the package $(pkg query '%n-%v (%o)' "$AZBSD_LIB_PKGBASE" 2> /dev/null) is installed (a dependency of a build tool): the build installs into the stage only"
    fi
    rm -rf "${stage:?}" && mkdir -p "$R" || { echo "azbsd-build: cannot make the stage $R" >&2; exit 2; }
    rm -f "$res"/*.tail "$res/bins-bad.txt" "$res/pic.txt" "$res/links.txt"
    : > "$res/summary.txt"; : > "$res/built.txt"; : > "$res/shared-bad.txt"
    printf 'flags:    %s\ncpu:      %s\n' "$CFLAGS" "${cpu_model:-?}" >> "$res/summary.txt"
    # the files and versions of the libraries of the installed packages (those it
    # needs) from their manifests: the owners of what its build finds there
    : > "$work/owners-seed.txt"; : > "$work/ifver.txt"
    for m in "$ifa"/*.txt; do
        [ -f "$m" ] || continue
        mp="$(awk '$1 == "prefix" { print $2; exit }' "$m")"
        if [ -n "$mp" ] && [ "$mp" != "$S" ]; then
            echo "azbsd-build: ${m##*/}: a library in $mp (its prefix line), not among the owners of $S"
            continue
        fi
        awk -v v="$work/ifver.txt" '$1 == "library" { n = $2 } $1 == "version" { print n, $2 >> v }
            n != "common" && ($1 == "file" || $1 == "link" || $1 == "soname" || $1 == "archive") { print n, $2 }' "$m" >> "$work/owners-seed.txt"
    done
    cp "$work/owners-seed.txt" "$work/owners.txt"
    say "$lib: needs $(needs_closure "$lib" | sed 's/^$/none/'); the libraries of azbsd installed in $S: $(ls "$ifa" 2> /dev/null | sed -n 's/\.txt$//p' | tr '\n' ' ')"
    set -- "$lib"
fi
# This CPU has to run code of the level (configure tests, the data tools of ICU):
# where it cannot, configure decides wrong without a word and ICU stops.
cpu_feats() {
    cc "-march=$1" -dM -E - < /dev/null 2>/dev/null |
        sed -n -E 's/^#define __(SSE4_2|POPCNT|AVX|AVX2|BMI|BMI2|FMA|F16C|LZCNT|MOVBE|AVX512F|AVX512BW|AVX512CD|AVX512DQ|AVX512VL)__ 1$/\1/p' |
        LC_ALL=C sort -u
}
cpu_feats "$cputype" > "$work/cpu-need"
cpu_feats native > "$work/cpu-have"
lacks="$(LC_ALL=C comm -23 "$work/cpu-need" "$work/cpu-have" | tr '\n' ' ' | sed 's/ *$//')"
if [ ! -s "$work/cpu-need" ] || [ -n "$lacks" ]; then
    why="${lacks:+lacks $lacks of}"
    printf '%-14s FAIL  this CPU (%s) %s -march=%s: code built for it cannot run here\n' \
        cpu "${cpu_model:-?}" "${why:-cannot tell the features of}" "$cputype" >> "$res/summary.txt"
    echo "azbsd-build: this CPU ${why:-cannot tell the features of} -march=$cputype; build on a CPU that has them, or set AZBSD_CPUTYPE to a lower level" >&2
    exit 1
fi
for n in "$@"; do
    [ -n "$(port_of "$n")" ] || { echo "azbsd-build: $n is not in $conf" >&2; exit 2; }
done
ports_check || { echo "ports tree     FAIL  $ports is not freebsd-ports $ports_commit of deps.conf" >> "$res/summary.txt"; report; exit 1; }
if [ "$mode" = static ]; then
    mkdir -p "$P"
    # the OpenSSL of security/openssl in the static tree (ssl_static)
    ssl_static || { printf '%-14s FAIL  %s\n' openssl "no OpenSSL of $O for the static tree (security/openssl)" >> "$res/summary.txt"; report; exit 1; }
else
    # what the shared build takes of the ports of this tree (security/openssl,
    # archivers/zstd), alone (ports_so)
    # shellcheck disable=SC2046
    ports_so $(ports_of "$lib") || { printf '%-14s FAIL  %s\n' ports "no $(ports_of "$lib") of the ports ($O, $L) for $lib (ports_so)" >> "$res/summary.txt"; report; exit 1; }
fi
# build_one and build_bundle set rc for the line of their library: the libraries
# that failed are kept apart, so that one built after them does not hide them
failed=""
for n in "$@"; do
    say "$n ($(port_of "$n"))"
    build_one "$n" || failed="$failed $n"
done
rc=0
if [ -n "$failed" ]; then
    rc=1
    say "failed:$failed"
fi
# The compilers of the build named in the text files of the tree (the *-config scripts of
# APR, ICU and curl, the libtool and apr_rules.mk of APR, the Makefile.inc of ICU) as those
# of the base system, cc, c++ and cpp (Mk/azbsd-cc-names.sh, 27.11.2026): clang of
# devel/llvm<N> (AZBSD_CC) and GCC of lang/gcc<N> (gcc_so) are build dependencies of the
# port only, and what a server builds against the trees (the PHP of azsupport-ports.sh of
# azsupport/php-src, the modules of apxs) takes the compiler they name; before the checks
# of finish and finish_so. --static: the static tree; --lib: the files of its stage but its
# licences, not those of the packages of its needs.
ccr=0
if [ "$mode" = static ]; then
    sh "$tools/../Mk/azbsd-cc-names.sh" "$P" > "$res/cc-names.txt" 2>&1 || ccr=$?
else
    if [ -d "$R" ]; then
        find "$R" -path "$R/share/licenses" -prune -o ! -type d -print | LC_ALL=C sort > "$work/cc-names-files"
    else
        : > "$work/cc-names-files"
    fi
    if [ -s "$work/cc-names-files" ]; then
        xargs sh "$tools/../Mk/azbsd-cc-names.sh" < "$work/cc-names-files" > "$res/cc-names.txt" 2>&1 || ccr=$?
    else
        echo "no file of $lib" > "$res/cc-names.txt"
    fi
fi
if [ "$ccr" != 0 ]; then
    printf '%-14s FAIL  %s\n' "cc names" "Mk/azbsd-cc-names.sh: $(tail -n 1 "$res/cc-names.txt")" >> "$res/summary.txt"
    rc=1
fi
sed 's/^/    /' "$res/cc-names.txt"
if [ "$mode" = static ]; then
    finish
    : > "$res/shared-bad.txt"
    # the OpenSSL of the tree is that of security/openssl (ssl_static): its links there, no .pc
    # of the tree naming that of the base system
    for l in libssl libcrypto; do
        [ -L "$P/lib/$l.so" ] && [ -f "$P/lib/$l.so" ] ||
            echo "$l.so: no link to the OpenSSL of security/openssl in $P/lib (ssl_static)" >> "$res/shared-bad.txt"
    done
    grep -l -E '(^|[^A-Za-z0-9_./-])(/usr)?/lib/lib(ssl|crypto)\.(so|a)' "$P"/lib/pkgconfig/*.pc 2>/dev/null |
        sed 's#.*/##; s#$#: names the OpenSSL of the base system by its path#' >> "$res/shared-bad.txt"
    # the interface of each library (see interfaces)
    # shellcheck disable=SC2046
    if ! interfaces "$ifd" $(libs_of_kind static); then
        printf '%-14s FAIL  %s\n' interfaces "no manifests of the libraries in $ifd" >> "$res/summary.txt"
        rc=1
    else
        nif=0
        for n in $(awk '{ print $1 }' "$res/built.txt"); do
            [ -s "$ifd/$n.txt" ] && grep -q '^archive ' "$ifd/$n.txt" && continue
            nif=$((nif + 1)); echo "$n: no archive in its manifest ($ifd/$n.txt)" >> "$res/shared-bad.txt"
        done
        [ "$nif" = 0 ] || printf '%-14s FAIL  %s\n' interfaces "$nif libraries without their files in $ifd (shared-bad.txt)" >> "$res/summary.txt"
    fi
else
    finish_so "$lib"
    # its files (those of the stage) after those of the libraries it needs
    lib_own "$lib" || echo "$lib: no list of the files of its stage" >> "$res/shared-bad.txt"
    nst="$(awk -v n="$lib" '$1 == n' "$work/owners.txt" | grep -c .)"
    # a file of another library of azbsd (the manifest of its package): the two packages
    # would have it both
    awk -v n="$lib" 'FILENAME == ARGV[1] { if (!($2 in o)) o[$2] = $1; next }
        $1 == n && ($2 in o) { print $2 ": a file of the library " o[$2] " (its package) too, in the stage of " n }' \
        "$work/owners-seed.txt" "$work/owners.txt" | LC_ALL=C sort -u >> "$res/shared-bad.txt"
    # the interface of the library (see interfaces)
    if ! interfaces "$ifd" "$lib"; then
        printf '%-14s FAIL  %s\n' interfaces "no manifest of $lib in $ifd" >> "$res/summary.txt"
        rc=1
    elif [ -s "$ifd/$lib.txt" ] && grep -q '^soname ' "$ifd/$lib.txt"; then
        # what it requires: among the libraries of its needs line and theirs
        cl=" $(needs_closure "$lib") "
        for r in $(awk '$1 == "requires" { print $2 }' "$ifd/$lib.txt"); do
            case "$cl" in
                *" $r "*) ;;
                *) echo "$lib: requires $r (its manifest), which is not among the libraries it needs ($(needs_closure "$lib" | sed 's/^$/none/')): add it to the needs line of $lib in deps.conf" >> "$res/shared-bad.txt" ;;
            esac
        done
    else
        echo "$lib: no shared library in its manifest ($ifd/$lib.txt)" >> "$res/shared-bad.txt"
        printf '%-14s FAIL  %s\n' interfaces "no shared library of $lib in its manifest (shared-bad.txt)" >> "$res/summary.txt"
    fi
    # its manifest is in the stage (ifd), its licences too; its VERSIONS below
fi
if [ -s "$res/shared-bad.txt" ]; then
    if [ "$mode" = lib ]; then bad="shared library"; else bad="static tree"; fi
    printf '%-14s FAIL  %s\n' "$bad" "$(wc -l < "$res/shared-bad.txt" | tr -d ' ') findings (shared-bad.txt): $(head -n 3 "$res/shared-bad.txt" | tr '\n' ' ')" >> "$res/summary.txt"
    rc=1
fi
manifest
# Known vulnerabilities of these versions (FreeBSD VuXML), for the report (none
# without network: the build of a port has none in poudriere).
pkg audit -F -q $(awk '{ print $2 }' "$res/built.txt") > "$res/audit.txt" 2>&1 || true
if [ "$rc" = 0 ] && [ ! -s "$res/pic.txt" ] && [ ! -s "$res/links.txt" ] && [ ! -s "$res/bins-bad.txt" ]; then
    if [ "$mode" = lib ]; then
        echo "installed: $lib ($nst files) into $stage" >> "$res/summary.txt"
    else
        echo "installed: the static tree $P ($(du -Ask "$P" | cut -f1) KB) and $A/share/doc/azbsd/VERSIONS" >> "$res/summary.txt"
    fi
    # the work directories of the ports, for the space of what is built after
    rm -rf "$work/wrk"
else
    rc=1
fi
report
exit "$rc"
