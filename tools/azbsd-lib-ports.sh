#!/bin/sh
# azbsd-lib-ports.sh - the ports of the shared libraries of azbsd, one for every library of
# the kind shared in deps.conf (aZ, 26.11.2026: «да», «ну так чего потом уж, делай сразу»),
# each the port of the origin of its lib line (the bundled curl: of its line of
# curl-deps.conf) with the name of the package of the official port and its files in
# /usr/local (aZ, 14.12.2026 12:40: «заменяем официальные пакеты на свои и расковыриваем
# azbsd либ порт на порты свои»; until then azbsd/<name>, the package azbsd-<name> in
# /usr/local/azbsd), made from the confs in files/ of the frozen port of the static tree (the
# directory of azbsd/ that has files/deps.conf):
#   Makefile    PORTNAME, PKGNAMEPREFIX, PKGNAMESUFFIX, PORTEPOCH and CATEGORIES of its
#               official port (so the name of its package and its epoch: pkg takes ours for an
#               upgrade of the official package of the same name), PORTVERSION (the version of
#               its take line, of the bundled curl in curl-deps.conf, else of its official
#               port), the release file of its take line or of curl-deps.conf as a distfile of
#               its own (MASTER_SITES and DISTFILES with DIST_SUBDIR azbsd of Makefile.common; a
#               GitHub archive without the name of the file gets ?dummy=/), COMMENT and WWW of
#               its official port with ours, LICENSE (and LICENSE_COMB, and the name and
#               permissions of a licence of its port that the framework does not know) of its
#               official port, but that of what the package has where the port names more
#               (lic_of_lib: apr, lz4, gettext), CONFLICTS_INSTALL of its official port but its
#               own name, LIB_DEPENDS on the ports of the libraries of its needs line (by the
#               shared library of each, so_of) and of the extras below, AZBSD_LIB (its name),
#               AZBSD_LIB_PORT (its port of FreeBSD, or bundle), AZBSD_LIB_CONF and
#               AZBSD_LIB_FILES (conf_lines_of and lib_files_of of tools/azbsd-build.sh,
#               taken from it: its lines of the confs and its files of files/, which its --lib
#               checks against the confs), AZBSD_HASH_OFFICIAL (its official port and the
#               directories of the official tree its MASTERDIR, DISTINFO_FILE, FILESDIR and
#               PATCHDIR are in; none for the bundled curl, which takes nothing of a port),
#               then Makefile.lib of the port of the static tree and bsd.port.mk
#   pkg-descr
#   distinfo    with a take line or of the bundled curl: SHA-256 of the confs, the size as
#               the distinfo files of this tree have it for the same SHA-256 (or of the
#               file in AZBSD_DISTDIR/azbsd, default /usr/ports/distfiles)
# The extras: GCC 16 to build the libraries of gcc_so of tools/azbsd-build.sh
# (AZBSD_GCC_SO), AZBSD_LIB_CC (gcc16 for those, base for those of cc_base: the annotation
# azbsd_cc of the package, Makefile.lib), libimagequant for gd (LIQ), and what the shared
# build of a library takes of the ports of this tree (ports_of of tools/azbsd-build.sh,
# 12.12.2026): ssl, USES=ssl (the OpenSSL of security/openssl: DEFAULT_VERSIONS ssl=openssl
# of tools/make.conf.in), zstd, the libzstd of archivers/zstd; for libpsl, which has no
# list built in, RUN_DEPENDS on the file of dns/public_suffix_list it reads (psl_run; aZ,
# 19.12.2026), with a note in the head of its Makefile and pkg-descr. A take line or a line of
# curl-deps.conf with $ # or \ in it is refused (they are values of make). The port of the
# static tree (azbsd/azbsd, frozen since 14.12.2026: aZ 12:42 «пока замораживаем проект»)
# keeps its Makefile.distfiles and distinfo as they are: nothing here writes or checks them.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
#
# Usage: sh tools/azbsd-lib-ports.sh [--check|--write] <official tree> [<make args>]
#   --check (default): every file as this script would write it, every take and
#     bundled file with its SHA-256 and size in the distinfo, x11-fonts/fontconfig (a
#     library of the kind static whose shared one is a port of this tree: its
#     DISTVERSION that of its take line, its AZBSD_LIB_REQUIRES the libraries of its needs
#     line), no port made here of a library that is no longer of the kind shared, the
#     needs lines (libraries of deps.conf, of the kind shared, no cycle); prints every
#     difference (diff -u) and every skip with the reason
#   --write: writes what differs (a distinfo keeps its TIMESTAMP when nothing else
#     changes), removes the files it made of a port of a library that is no longer of
#     the kind shared; then the same checks
#   <official tree>: freebsd-ports at the commit of deps.conf (Mk/ and the Makefile,
#     the makefiles and the distinfo of the ports of the libraries are enough)
#   <make args>: those tools/check-tree.sh gives make (on Linux bmake with -m of its
#     sys.mk and of the official Mk/, the variables of a FreeBSD 15.1 amd64 machine);
#     none: make on FreeBSD, bmake elsewhere with such arguments of its own
#     (MAKE_CONF: the make.conf to read, as for check-tree.sh)
# Exit status: 0 the ports are those of the confs (--check) or were written; 1 a
# difference (--check), something missing (a version, a licence, a size, a port) or
# a make that failed; 2 usage or setup.

set -u
mode=check
case "${1:-}" in
    --check) shift ;;
    --write) mode=write; shift ;;
esac
usage() { echo "usage: sh tools/azbsd-lib-ports.sh [--check|--write] <official tree> [<make args>]" >&2; exit 2; }
[ $# -ge 1 ] || usage
case "$1" in -*) usage ;; esac
off="$(cd "$1" 2> /dev/null && pwd)" || { echo "azbsd-lib-ports: no directory $1" >&2; exit 2; }
shift
[ -f "$off/Mk/bsd.port.mk" ] || { echo "azbsd-lib-ports: $off has no Mk/bsd.port.mk: not a ports tree" >&2; exit 2; }
top="$(cd "$(dirname "$0")/.." && pwd)"
bs="$top/tools/azbsd-build.sh"
[ -f "$bs" ] || { echo "azbsd-lib-ports: no $bs" >&2; exit 2; }

# the port of the static tree: the directory of azbsd/ with files/deps.conf
sp=""
for f in "$top"/azbsd/*/files/deps.conf; do
    [ -f "$f" ] || continue
    [ -z "$sp" ] || { echo "azbsd-lib-ports: two ports with files/deps.conf: $sp and ${f%/files/deps.conf}" >&2; exit 2; }
    sp="${f%/files/deps.conf}"
done
[ -n "$sp" ] || { echo "azbsd-lib-ports: no azbsd/*/files/deps.conf in $top" >&2; exit 2; }
spr="${sp#"$top"/}"
files="$sp/files"
conf="$files/deps.conf"
# the line that marks a Makefile written here (and the start of the comment of its origin)
mark="made by tools/azbsd-lib-ports.sh"

os="$(uname -s)"
if [ -z "${MAKE:-}" ]; then
    if [ "$os" = FreeBSD ]; then MAKE=make; else MAKE=bmake; fi
fi
command -v "$MAKE" > /dev/null 2>&1 || { echo "azbsd-lib-ports: no $MAKE (Linux: bmake)" >&2; exit 2; }
tmp="$(mktemp -d "${TMPDIR:-/tmp}/azbsd-lib-ports.XXXXXX")" || { echo "azbsd-lib-ports: no temporary directory" >&2; exit 2; }
trap 'rm -rf "${tmp:?}"' EXIT
trap 'exit 1' INT TERM
# no make arguments: those of tools/check-tree.sh (the official tree, this tree as the
# overlay, no saved options; on Linux a sys.mk and the machine of the VM)
if [ $# -eq 0 ]; then
    mc=/dev/null
    if [ -n "${MAKE_CONF:-}" ]; then
        mc="$(cd "$(dirname "$MAKE_CONF")" 2> /dev/null && pwd)/${MAKE_CONF##*/}"
        [ -f "$mc" ] || { echo "azbsd-lib-ports: no make.conf $MAKE_CONF" >&2; exit 2; }
    fi
    mkdir -p "$tmp/dbdir" "$tmp/wrk"
    set -- PORTSDIR="$off" OVERLAYS="$top" PORT_DBDIR="$tmp/dbdir" WRKDIRPREFIX="$tmp/wrk" __MAKE_CONF="$mc"
    if [ "$os" != FreeBSD ]; then
        mkdir -p "$tmp/mk"
        printf '%s\n' '# sys.mk of azbsd-lib-ports.sh, as that of check-tree.sh' \
            'MACHINE=	amd64' 'MACHINE_ARCH=	amd64' 'MACHINE_CPUARCH=	amd64' \
            'AR?=	ar' 'CC?=	cc' 'CXX?=	c++' 'CPP?=	cpp' 'LD?=	ld' 'NM?=	nm' 'OBJCOPY?=	objcopy' 'RANLIB?=	ranlib' \
            'CFLAGS?=	-O2 -pipe' 'CXXFLAGS?=	${CFLAGS:N-std=*}' \
            '.if defined(__MAKE_CONF) && exists(${__MAKE_CONF})' '.include "${__MAKE_CONF}"' '.endif' > "$tmp/mk/sys.mk"
        set -- -m "$tmp/mk" -m "$off/Mk" "$@" OPSYS=FreeBSD OSVERSION=1501000 OSREL=15.1 _OSRELEASE=15.1-RELEASE \
            ARCH=amd64 UNAME_s=FreeBSD UNAME_r=15.1-RELEASE UNAME_p=amd64 UNAME_m=amd64 \
            CONFIGURE_MAX_CMD_LEN=262144 _SMP_CPUS=2
    fi
fi

# The functions of the confs of tools/azbsd-build.sh, taken from it, so that the
# lines and files written here are those its --lib checks
fns="$(awk -v names=" port_of has_kind take_of libs_of_kind needs_of needs_closure conf_lines_of lib_files_of ports_of " '
    !inf && /^[a-z_]+\(\) *\{/ {
        fn = substr($0, 1, index($0, "(") - 1)
        if (index(names, " " fn " ") == 0) next
        print; if ($0 !~ /\}[ \t]*$/) inf = 1; next
    }
    inf { print; if ($0 ~ /^\}/) inf = 0 }' "$bs")"
eval "$fns"
for f in port_of has_kind take_of libs_of_kind needs_of needs_closure conf_lines_of lib_files_of ports_of; do
    command -v "$f" > /dev/null 2>&1 || { echo "azbsd-lib-ports: no function $f in $bs" >&2; exit 2; }
done
libs_all="$(awk '$1 == "lib" { print $2 }' "$conf")"
gcc_so="$(sed -n 's/^gcc_so="\${AZBSD_GCC_SO-\(.*\)}"$/\1/p' "$bs")"
[ -n "$gcc_so" ] || { echo "azbsd-lib-ports: no gcc_so in $bs" >&2; exit 2; }
cc_base="$(sed -n 's/^cc_base="\${AZBSD_CC_BASE-\(.*\)}"$/\1/p' "$bs")"
[ -n "$cc_base" ] || { echo "azbsd-lib-ports: no cc_base in $bs" >&2; exit 2; }
libs="$(libs_of_kind shared)"
# the Public Suffix List libpsl reads at run time (PSL_DISTFILE of s_libpsl)
psl_run='${LOCALBASE}/share/public_suffix_list/public_suffix_list.dat:dns/public_suffix_list'

rc=0
nok=0; nnew=0; ndiff=0; nmiss=0
say() { printf '%s\n' "$*"; }
miss() { say "MISSING $*"; nmiss=$((nmiss + 1)); rc=1; }

sha_of() { if command -v sha256 > /dev/null 2>&1; then sha256 -q "$1"; else sha256sum < "$1" | cut -c1-64; fi; }
size_of() { wc -c < "$1" | tr -d ' '; }
# normpath <path>: without . and .. parts
normpath() {
    printf '%s\n' "$1" | awk -F/ '{ n = 0
        for (i = 1; i <= NF; i++) { if ($i == "" || $i == ".") continue; if ($i == "..") { if (n > 0) n--; continue } p[++n] = $i }
        s = ""; for (i = 1; i <= n; i++) s = s "/" p[i]; print (s == "" ? "/" : s) }'
}

# origin_of <name>: the port of a library: the origin of its lib line, or of its line of
# curl-deps.conf (the bundled curl); nothing when it has none
origin_of() {
    _p="$(port_of "$1")"
    if [ "$_p" = bundle ]; then
        awk -v n="$1" '!/^#/ && NF >= 7 && $1 == n { print $3; exit }' "$files/curl-deps.conf"
    else
        printf '%s\n' "$_p"
    fi
}
# so_of <name>: the shared library of a library its dependents name in LIB_DEPENDS (as the
# official ports name it: libpng16.so of graphics/png, libtidy5.so of www/tidy-html5 ...)
so_of() {
    case "$1" in
        apr) echo libapr-1.so ;;
        c-ares) echo libcares.so ;;
        freetype2) echo libfreetype.so ;;
        gettext) echo libintl.so ;;
        icu) echo libicuuc.so ;;
        mozjpeg) echo libjpeg.so ;;
        oniguruma) echo libonig.so ;;
        png) echo libpng16.so ;;
        slang) echo libslang.so ;;
        svtav1) echo libSvtAv1Enc.so ;;
        tidy) echo libtidy5.so ;;
        lib*) echo "$1.so" ;;
        *) echo "lib$1.so" ;;
    esac
}

# offinfo <origin>: make -V of an official port into $tmp/off/<origin with _>: lines 1
# PORTVERSION, 2 LICENSE, 3 LICENSE_COMB, 4 MASTERDIR, 5 DISTINFO_FILE, 6 FILESDIR, 7
# PATCHDIR, 8 PORTNAME, 9 PKGNAMEPREFIX, 10 PKGNAMESUFFIX, 11 PORTEPOCH, 12 CATEGORIES, 13
# COMMENT, 14 WWW, 15 CONFLICTS_INSTALL. The regular expressions of BSD that the regex of
# another system lacks ([[:>:]] in the DISTNAME of databases/sqlite3): once more with
# DISTNAME given, which none of these values comes from.
offinfo() {
    _oo="$1"; shift
    _of="$tmp/off/$(printf '%s' "$_oo" | tr / _)"
    [ -f "$_of" ] && return 0
    mkdir -p "$tmp/off"
    if [ ! -f "$off/$_oo/Makefile" ]; then
        echo "no port $_oo in $off" > "$_of.err"
        return 1
    fi
    set -- -V PORTVERSION -V LICENSE -V LICENSE_COMB -V MASTERDIR -V DISTINFO_FILE -V FILESDIR -V PATCHDIR \
        -V PORTNAME -V PKGNAMEPREFIX -V PKGNAMESUFFIX -V PORTEPOCH -V CATEGORIES -V COMMENT -V WWW \
        -V CONFLICTS_INSTALL "$@"
    if ! "$MAKE" -C "$off/$_oo" "$@" > "$_of.tmp" 2> "$_of.err" < /dev/null; then
        say "SKIP    make -V of $_oo failed ($(grep -v '^[[:space:]]*$' "$_of.err" | head -n 1)): again with DISTNAME on the command line"
        "$MAKE" -C "$off/$_oo" "$@" DISTNAME=azbsd-lib-ports > "$_of.tmp" 2> "$_of.err" < /dev/null || return 1
    fi
    mv "$_of.tmp" "$_of"
}
# offv <origin> <line>: a value of offinfo
offv() { sed -n "${2}p" "$tmp/off/$(printf '%s' "$1" | tr / _)"; }
# offvar <origin> <variable> <make args>: one variable of an official port (again with
# DISTNAME given, as offinfo); "?" and 1 when make fails
offvar() {
    _o="$1" _v="$2"; shift 2
    if _r="$("$MAKE" -C "$off/$_o" "$@" -V "$_v" 2> /dev/null < /dev/null)" ||
        _r="$("$MAKE" -C "$off/$_o" "$@" DISTNAME=azbsd-lib-ports -V "$_v" 2> /dev/null < /dev/null)"; then
        printf '%s\n' "$_r"
        return 0
    fi
    echo "?"
    return 1
}

# The sizes of the distfiles of this tree: the distinfo files of its ports that have
# distfiles of DIST_SUBDIR azbsd ("<file> <SHA-256> <size>", file under azbsd/)
for d in "$top"/*/*/distinfo; do
    [ -f "$d" ] || continue
    grep -q '^SHA256 (azbsd/' "$d" || continue
    awk '$1 == "SHA256" { f = $2; gsub(/[()]/, "", f); s[f] = $4 } $1 == "SIZE" { f = $2; gsub(/[()]/, "", f); z[f] = $4 }
        END { for (f in s) if (f in z) print f, s[f], z[f] }' "$d"
done | LC_ALL=C sort -u > "$tmp/sizes"
ddir="${AZBSD_DISTDIR:-/usr/ports/distfiles}/azbsd"
# size <file> <SHA-256>: its size, from the distinfo files or the file in ddir; nothing
size() {
    _z="$(awk -v f="azbsd/$1" -v s="$2" '$1 == f && $2 == s { print $3; exit }' "$tmp/sizes")"
    if [ -z "$_z" ] && [ -f "$ddir/$1" ] && [ "$(sha_of "$ddir/$1")" = "$2" ]; then _z="$(size_of "$ddir/$1")"; fi
    printf '%s' "$_z"
}

# lic_of_lib <name>: "<LICENSE>|<why>" for a library whose package has less than its
# official port, whose LICENSE names what that port installs (main session, 26.11.2026:
# the licence of a package of a library names what the package ships); nothing for the
# others, which take LICENSE and LICENSE_COMB of their official ports
lic_of_lib() {
    case "$1" in
        apr) echo "APACHE20|APR and APR-util without Berkeley DB (--without-berkeley-db): the BSD4CLAUSE of the option BDB1 of its port is not in it" ;;
        lz4) echo "BSD2CLAUSE|the library alone: the GPLv2 of its port is that of the program lz4" ;;
        gettext) echo "LGPL21+|libintl alone: the GPLv3+ of its port is that of the programs of gettext-runtime" ;;
    esac
}

# makeval <text>: refused when make would take it for something else
makeval() {
    case "$1" in *'$'* | *'#'* | *'\'*) return 1 ;; esac
    return 0
}

# site <url> <distfile>: the MASTER_SITES entry that gives <url> for <distfile>: its
# directory; the URL with ?dummy=/ when its last part is not the name of the file (a
# tarball of codeload.github.com); GNU/<dir> for ftp.gnu.org (its mirrors)
site() {
    case "$1" in
        */"$2")
            _d="${1%"$2"}"
            case "$_d" in https://ftp.gnu.org/gnu/*) _d="GNU/${_d#https://ftp.gnu.org/gnu/}"; _d="${_d%/}" ;; esac
            printf '%s' "$_d" ;;
        *) printf '%s?dummy=/' "$1" ;;
    esac
}

# dists <name>: the distfiles of a library, "<file> <SHA-256> <site>..." a line each:
# its take line (the file of its first address, every address a site), or its line of
# curl-deps.conf (the distfile with / made _, as tools/azbsd-curl-sources.sh keeps it);
# nothing for a port without them
dists() {
    _n="$1"
    if [ "$(port_of "$_n")" = bundle ]; then
        awk -v n="$_n" '!/^#/ && NF >= 7 && $1 == n { print $5, $6, $7 }' "$files/curl-deps.conf" |
            while read -r _df _s _u; do
                _f="$(printf '%s' "$_df" | tr / _)"
                printf '%s %s %s\n' "$_f" "$_s" "$(site "$_u" "$_f")"
            done
        return 0
    fi
    _t="$(take_of "$_n")"
    [ -n "$_t" ] || return 0
    # shellcheck disable=SC2086
    set -- $_t
    _f="${2%%,*}"; _f="${_f##*/}"
    _l="$_f $3"
    for _u in $(printf '%s' "$2" | tr ',' ' '); do
        if [ "${_u##*/}" != "$_f" ]; then
            say "SKIP    the address $_u of the take line of $_n: not the file $_f of its first address" >&2
            continue
        fi
        _l="$_l $(site "$_u" "$_f")"
    done
    printf '%s\n' "$_l"
}
# groups of a library's distfiles: take (a take line), bundle (curl-deps.conf)
dgroup() {
    if [ "$(port_of "$1")" != bundle ]; then echo take
    else echo bundle
    fi
}

# mk_sites, mk_files <file of distfiles>: the lines of MASTER_SITES= and DISTFILES= of
# the distfiles ("<file> <SHA-256> <site>... <group>" a line each), continued with
# backslashes
mk_sites() {
    awk '{ for (i = 3; i < NF; i++) { ns++; ms[ns] = $i ":" $NF } }
        END { for (i = 1; i <= ns; i++) printf "%s%s%s\n", (i == 1 ? "MASTER_SITES=\t" : "\t\t"), ms[i], (i < ns ? " \\" : "") }' "$1"
}
mk_files() {
    awk '{ nd++; df[nd] = $1 ":" $NF }
        END { for (i = 1; i <= nd; i++) printf "%s%s%s\n", (i == 1 ? "DISTFILES=\t" : "\t\t"), df[i], (i < nd ? " \\" : "") }' "$1"
}
# mk_list <variable> <values>: a line of make of the values, one a line after the first,
# continued with backslashes
mk_list() {
    _v="$1"; shift
    printf '%s\n' "$@" | awk -v v="$_v" '{ l[++n] = $0 }
        END { for (i = 1; i <= n; i++) printf "%s%s%s\n", (i == 1 ? v "=\t" (length(v) < 7 ? "\t" : "") : "\t\t"), l[i], (i < n ? " \\" : "") }'
}
# mk_distinfo <file of dists> <out>: a distinfo of these distfiles (no TIMESTAMP)
mk_distinfo() {
    : > "$2"
    while read -r _f _s _rest; do
        printf 'SHA256 (azbsd/%s) = %s\n' "$_f" "$_s" >> "$2"
        _z="$(size "$_f" "$_s")"
        if [ -n "$_z" ]; then
            printf 'SIZE (azbsd/%s) = %s\n' "$_f" "$_z" >> "$2"
        else
            miss "SIZE of azbsd/$_f (SHA-256 $_s): in no distinfo of this tree; put the file into $ddir (AZBSD_DISTDIR) and write again"
        fi
    done < "$1"
}

# put <new file> <path in the tree>: compare (distinfo: without its TIMESTAMP), and with
# --write write it
put() {
    _new="$1" _p="$2" _t="$top/$2" _was=""
    [ ! -f "$_t" ] || _was=1
    case "$_p" in */distinfo) _cmp="$tmp/cmp.old"; grep -v '^TIMESTAMP' "$_t" > "$_cmp" 2> /dev/null ;; *) _cmp="$_t" ;; esac
    if [ -f "$_t" ] && cmp -s "$_new" "$_cmp"; then
        return 0
    fi
    if [ "$mode" = write ]; then
        mkdir -p "${_t%/*}"
        case "$_p" in
            */distinfo) { echo "TIMESTAMP = $(date +%s)"; cat "$_new"; } > "$_t" ;;
            *) cp "$_new" "$_t" ;;
        esac
        if [ -n "$_was" ]; then say "WROTE   $_p"; else say "WROTE   $_p (new)"; fi
        nnew=$((nnew + 1))
    else
        if [ -f "$_t" ]; then
            say "DIFF    $_p:"
            diff -u "$_cmp" "$_new" | sed -e '1,2d' -e 's/^/        /'
        else
            say "DIFF    $_p: not there"
        fi
        ndiff=$((ndiff + 1)); rc=1
    fi
}

# --- the needs lines -----------------------------------------------------------------
awk '$1 == "needs" { print $2 }' "$conf" | LC_ALL=C sort | uniq -d | while read -r n; do
    say "FAIL    two needs lines of $n in deps.conf"
done | grep . && rc=1
for n in $(awk '$1 == "needs" { print $2 }' "$conf"); do
    if [ -z "$(port_of "$n")" ]; then say "FAIL    needs $n: no lib line of $n in deps.conf"; rc=1; continue; fi
    if ! has_kind "$n" shared && [ ! -f "$top/$(port_of "$n")/Makefile" ]; then
        say "FAIL    needs $n: $n is not of the kind shared and its port $(port_of "$n") is not in this tree"; rc=1
    fi
    for l in $(needs_of "$n"); do
        if [ -z "$(port_of "$l")" ]; then say "FAIL    needs $n: $l has no lib line in deps.conf"; rc=1
        elif ! has_kind "$l" shared; then say "FAIL    needs $n: $l is not of the kind shared (no port of its own)"; rc=1
        fi
    done
    case " $(needs_closure "$n") " in *" $n "*) say "FAIL    needs $n: a cycle ($n needs itself through $(needs_closure "$n"))"; rc=1 ;; esac
done

# --- the ports of the libraries --------------------------------------------------------
mkdir -p "$tmp/new"
: > "$tmp/origins"
for n in $libs; do
    port="$(port_of "$n")"
    origin="$(origin_of "$n")"
    if [ "$port" = bundle ]; then
        ver="$(awk -v n="$n" '!/^#/ && NF >= 7 && $1 == n { print $2; exit }' "$files/curl-deps.conf")"
        [ -n "$origin" ] && [ -n "$ver" ] || { miss "$n: a library of the bundled curl without its line in curl-deps.conf"; continue; }
    else
        ver="$(take_of "$n" | awk '{ print $1 }')"
    fi
    case "$origin" in
        */*) ;;
        *) say "FAIL    $n: the origin $origin of its line is not <category>/<port>"; rc=1; continue ;;
    esac
    if grep -qxF "$origin" "$tmp/origins"; then say "FAIL    $n: its origin $origin is that of another library"; rc=1; continue; fi
    echo "$origin" >> "$tmp/origins"
    if ! offinfo "$origin" "$@"; then
        say "FAIL    $n: make -V of $origin: $(grep -v '^[[:space:]]*$' "$tmp/off/$(printf '%s' "$origin" | tr / _).err" | head -n 2 | tr '\n' ' ')"
        rc=1; continue
    fi
    hoff=""
    if [ "$port" != bundle ]; then
        [ -n "$ver" ] || ver="$(offv "$origin" 1)"
        # the official ports it is built from: its own and those of its MASTERDIR,
        # DISTINFO_FILE, FILESDIR and PATCHDIR
        hoff="$(for i in 4 5 6 7; do
                p="$(normpath "$(offv "$origin" "$i")")"
                case "$p" in "$off"/*/*) p="${p#"$off"/}"; echo "$p" | cut -d/ -f1-2 ;; esac
            done | grep -v -F -x "$origin" | grep -v '^Mk/' | LC_ALL=C sort -u | tr '\n' ' ' | sed 's/ $//')"
        hoff="$origin${hoff:+ $hoff}"
    fi
    lic="$(offv "$origin" 2)" lcomb="$(offv "$origin" 3)" lwhy=""
    lov="$(lic_of_lib "$n")"
    if [ -n "$lov" ]; then
        lwhy="${lov#*|} (LICENSE of $origin: $lic${lcomb:+, $lcomb})"
        lic="${lov%%|*}" lcomb=""
    fi
    [ -n "$ver" ] || { miss "$n: no version (its take line, curl-deps.conf or PORTVERSION of $origin)"; continue; }
    # a make too old for the official tree gives no error for what it cannot evaluate
    # (bmake 20200710 and the :On of devel/readline: 8.3.:[-1]})
    case "$ver" in
        *[!0-9A-Za-z._+-]*) say "FAIL    $n: the version $ver ($origin): not a version, a make too old for the official tree? ($MAKE)"; rc=1; continue ;;
    esac
    [ -n "$lic" ] || { miss "$n: no LICENSE of $origin"; continue; }
    pname="$(offv "$origin" 8)" ppre="$(offv "$origin" 9)" psuf="$(offv "$origin" 10)"
    pepoch="$(offv "$origin" 11)" pcat="$(offv "$origin" 12)" pcom="$(offv "$origin" 13)" pwww="$(offv "$origin" 14)"
    [ -n "$pname" ] && [ -n "$pcat" ] && [ -n "$pcom" ] || { miss "$n: no PORTNAME, CATEGORIES or COMMENT of $origin"; continue; }
    [ "${pcat%% *}" = "${origin%%/*}" ] || { say "FAIL    $n: the first category of $origin is ${pcat%% *}, not ${origin%%/*}"; rc=1; continue; }
    pkgbase="$ppre$pname$psuf"
    # the conflicts of the official port, but the name of its own package
    pconf="$(offv "$origin" 15 | tr ' ' '\n' | grep . | grep -v -x -F "$pkgbase" | tr '\n' ' ' | sed 's/ $//')"
    cl="$(conf_lines_of "$n")" fl="$(lib_files_of "$n")"
    if ! makeval "$cl"; then say "FAIL    $n: its lines of the confs have \$, # or \\ (values of make): $cl"; rc=1; continue; fi
    if ! makeval "$pcom$pconf"; then say "FAIL    $n: COMMENT or CONFLICTS_INSTALL of $origin have \$, # or \\"; rc=1; continue; fi
    # a # of WWW (an anchor: dns/libidn2) as make takes it, \#
    case "$pwww" in *'$'* | *'\'*) say "FAIL    $n: WWW of $origin has \$ or \\"; rc=1; continue ;; esac
    pwww="$(printf '%s' "$pwww" | sed 's/#/\\#/g')"
    # LIB_DEPENDS: the ports of the libraries of its needs line, libimagequant (gd), libzstd
    # (ports_of: zstd)
    lds=""
    for l in $(needs_of "$n"); do lds="$lds $(so_of "$l"):$(origin_of "$l")"; done
    [ "$n" != gd ] || lds="$lds libimagequant.so:graphics/libimagequant"
    po="$(ports_of "$n")"
    case " $po " in *" zstd "*) lds="$lds libzstd.so:archivers/zstd" ;; esac
    d="$tmp/new/$n"
    mkdir -p "$d"
    dists "$n" > "$d/dists.txt"
    i=0
    while read -r f s rest; do
        i=$((i + 1))
        printf '%s %s %s %s\n' "$f" "$s" "$rest" "$(dgroup "$n" "$i")"
    done < "$d/dists.txt" > "$d/dists2.txt"
    if [ "$port" = bundle ]; then via="the bundled curl, $origin"; else via="$origin"; fi
    {
        echo "# $origin of azsupport/ports: the shared library $n of azbsd under the name of the official"
        echo "# package, $mark from its lines of"
        echo "# $spr/files/deps.conf$( [ "$port" = bundle ] && echo ' and curl-deps.conf'): do not edit; --write makes it again."
        if [ "$n" = libpsl ]; then
            # the run dependency below (psl_run): what differs from the official port
            echo "# Unlike the official port, no Public Suffix List built in (aZ, 19.12.2026 18:26: «не надо"
            echo "# вшивать»): libpsl reads at run time the file of the package public_suffix_list,"
            echo "# \${LOCALBASE}/share/public_suffix_list/public_suffix_list.dat (PSL_DISTFILE, its"
            echo "# psl_dist_filename(); s_libpsl of tools/azbsd-build.sh, lib_libpsl of"
            echo "# $spr/files/curl/build-libcurl.sh), a dependency to run: curl, wget and every"
            echo "# package on libcurl take a new list with that package, without a new libpsl or curl."
        fi
        echo "# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)"
        echo
        printf 'PORTNAME=\t%s\n' "$pname"
        printf 'PORTVERSION=\t%s\n' "$ver"
        case "$pepoch" in ""|0) ;; *) printf 'PORTEPOCH=\t%s\n' "$pepoch" ;; esac
        printf 'CATEGORIES=\t%s\n' "$pcat"
        if [ -s "$d/dists2.txt" ]; then mk_sites "$d/dists2.txt"; fi
        [ -z "$ppre" ] || printf 'PKGNAMEPREFIX=\t%s\n' "$ppre"
        [ -z "$psuf" ] || printf 'PKGNAMESUFFIX=\t%s\n' "$psuf"
        if [ -s "$d/dists2.txt" ]; then mk_files "$d/dists2.txt"; fi
        echo
        printf 'COMMENT=\t%s (of azsupport/ports)\n' "$pcom"
        # shellcheck disable=SC2086
        mk_list WWW $pwww https://github.com/azsupport/ports
        echo
        [ -z "$lwhy" ] || echo "# the licence of what this package has: $lwhy"
        printf 'LICENSE=\t%s\n' "$lic"
        [ -z "$lcomb" ] || printf 'LICENSE_COMB=\t%s\n' "$lcomb"
        for l in $lic; do
            # a licence the framework does not know: its name and permissions as its port has them
            ln="$(offvar "$origin" "LICENSE_NAME_$l" "$@")" || { say "FAIL    $n: make -V LICENSE_NAME_$l of $origin failed" >&2; rc=1; continue; }
            [ -n "$ln" ] || continue
            printf 'LICENSE_NAME_%s=\t%s\n' "$l" "$ln"
            lp="$(offvar "$origin" "LICENSE_PERMS_$l" "$@")"; [ -z "$lp" ] || printf 'LICENSE_PERMS_%s=\t%s\n' "$l" "$lp"
            lg="$(offvar "$origin" "LICENSE_GROUPS_$l" "$@")"; [ -z "$lg" ] || printf 'LICENSE_GROUPS_%s=\t%s\n' "$l" "$lg"
            printf 'LICENSE_TEXT_%s=\tthe licence files of %s are in share/licenses/%s\n' "$l" "$n" "$pkgbase"
        done
        # the compiler of the library (gcc_so, cc_base of tools/azbsd-build.sh): the annotation
        # azbsd_cc of its package (Makefile.lib), GCC 16 to build
        case " $gcc_so " in *" $n "*) echo; printf 'BUILD_DEPENDS=\tgcc16:lang/gcc16\n'; printf 'AZBSD_LIB_CC=\tgcc16\n' ;; esac
        case " $cc_base " in *" $n "*) echo; printf 'AZBSD_LIB_CC=\tbase\n' ;; esac
        if [ -n "$lds" ]; then
            echo
            # shellcheck disable=SC2086
            mk_list LIB_DEPENDS $(printf '%s\n' $lds | LC_ALL=C sort -u)
        fi
        # libpsl: the file of its Public Suffix List (the head comment above)
        if [ "$n" = libpsl ]; then echo; printf 'RUN_DEPENDS=\t%s\n' "$psl_run"; fi
        case " $po " in *" ssl "*) echo; printf 'USES=\t\tssl\n' ;; esac
        [ -z "$pconf" ] || { echo; printf 'CONFLICTS_INSTALL=\t%s\n' "$pconf"; }
        echo
        printf 'AZBSD_LIB=\t\t%s\n' "$n"
        printf 'AZBSD_LIB_PORT=\t%s\n' "$port"
        printf 'AZBSD_LIB_CONF=\t%s\n' "$cl"
        printf 'AZBSD_LIB_FILES=\t%s\n' "$fl"
        printf 'AZBSD_HASH_OFFICIAL=\t%s\n' "$hoff"
        echo
        printf '.include "${.CURDIR:H:H}/%s/Makefile.lib"\n' "$spr"
        echo '.include <bsd.port.mk>'
    } | sed 's/[ \t]*$//' > "$d/Makefile"
    {
        echo "$n of azbsd under the name of the official package $pkgbase: its shared library,"
        if [ "$port" = bundle ]; then
            echo "headers, pkg-config files and *-config scripts in /usr/local, built from its release of"
            echo "the bundled curl (its line of curl-deps.conf) with the options of the static one,"
        else
            echo "headers, pkg-config files and *-config scripts in /usr/local, built from the FreeBSD"
            echo "port $origin (its version, distfiles and patches at the commit of deps.conf, or the"
            echo "release of its take line) with the options of the static one,"
        fi
        w="no run path"
        case " $po " in *" ssl "*) w="$w, the OpenSSL of security/openssl" ;; esac
        case " $po " in *" zstd "*) w="$w, the libzstd of archivers/zstd" ;; esac
        echo "$w, for the packages of azsupport/ports in the place of the"
        echo "official package; its licences in share/licenses/$pkgbase and its manifest"
        echo "share/azbsd/interface/$n.txt (the interface the ports that link it take into their"
        echo "hash)."
        if [ "$n" = libpsl ]; then
            echo "No Public Suffix List built in: it reads that of the package public_suffix_list,"
            echo "share/public_suffix_list/public_suffix_list.dat, a dependency, at run time."
        fi
    } > "$d/pkg-descr"
    put "$d/Makefile" "$origin/Makefile"
    put "$d/pkg-descr" "$origin/pkg-descr"
    if [ -s "$d/dists.txt" ]; then
        mk_distinfo "$d/dists.txt" "$d/distinfo"
        put "$d/distinfo" "$origin/distinfo"
    elif [ -f "$top/$origin/distinfo" ]; then
        if [ "$mode" = write ]; then rm -f "${top:?}/$origin/distinfo"; say "REMOVED $origin/distinfo (no distfiles)"
        else say "DIFF    $origin/distinfo: there, but the port has no distfiles"; ndiff=$((ndiff + 1)); rc=1; fi
    fi
    nok=$((nok + 1))
    dl="$(awk '{ printf "%s%s", (NR > 1 ? " " : ""), $1 }' "$d/dists.txt")"
    case "$pepoch" in ""|0) pe="" ;; *) pe=",$pepoch" ;; esac
    nd="$(needs_of "$n" | tr '\n' ' ' | sed 's/ $//')"
    say "PORT    $origin $pkgbase-$ver$pe ($n; $via; needs: ${nd:-none}; files: ${fl:-none}; distfiles: ${dl:-none})"
done

# --- a library of the kind static whose shared library is a port of this tree ----------
for n in $libs_all; do
    has_kind "$n" shared && continue
    [ -n "$(needs_of "$n")" ] || continue
    o="$(port_of "$n")"
    if [ ! -f "$top/$o/Makefile" ]; then miss "$o: the port of the shared $n (its needs line in deps.conf)"; continue; fi
    if ! "$MAKE" -C "$top/$o" "$@" -V DISTVERSION -V AZBSD_LIB_REQUIRES -V AZBSD_LIB > "$tmp/fc.out" 2> "$tmp/fc.err" < /dev/null; then
        say "FAIL    $o: make -V: $(grep -v '^[[:space:]]*$' "$tmp/fc.err" | head -n 1)"; rc=1; continue
    fi
    tv="$(take_of "$n" | awk '{ print $1 }')"
    dv="$(sed -n 1p "$tmp/fc.out")"
    al="$(sed -n 2p "$tmp/fc.out" | tr ' ' '\n' | grep . | LC_ALL=C sort | tr '\n' ' ' | sed 's/ $//')"
    nl="$(needs_of "$n" | LC_ALL=C sort | tr '\n' ' ' | sed 's/ $//')"
    w=""
    if [ -n "$tv" ] && [ "$dv" != "$tv" ]; then w="$w DISTVERSION $dv, the take line of $n $tv;"; fi
    [ "$al" = "$nl" ] || w="$w AZBSD_LIB_REQUIRES names $al, the needs line of $n $nl;"
    [ "$(sed -n 3p "$tmp/fc.out")" = "$n" ] || w="$w AZBSD_LIB is $(sed -n 3p "$tmp/fc.out"), not $n;"
    # its distinfo: the SHA-256 of the take line for the file of its first address
    if [ -n "$tv" ]; then
        # shellcheck disable=SC2046
        set -- $(take_of "$n") "$@"
        tf="${2%%,*}"; tf="${tf##*/}"; ts="$3"
        shift 4
        ds="$(awk -v f="($tf)" '$1 == "SHA256" && ($2 == f || $2 ~ ("/" tf "\\)$")) { print $4; exit }' "$top/$o/distinfo" 2> /dev/null)"
        [ "$ds" = "$ts" ] || w="$w its distinfo has SHA-256 ${ds:-none} for $tf, the take line of $n $ts;"
    fi
    if [ -n "$w" ]; then say "DIFF    $o:$w"; ndiff=$((ndiff + 1)); rc=1; else say "OK      $o $dv (the shared $n; AZBSD_LIB_REQUIRES $al)"; fi
done

# --- ports made here of a library that is no longer of the kind shared ------------------
for mf in "$top"/*/*/Makefile; do
    [ -f "$mf" ] || continue
    d="${mf%/Makefile}"; x="${d#"$top"/}"
    grep -q "^# .*$mark" "$mf" || continue
    grep -qxF "$x" "$tmp/origins" && continue
    if [ "$mode" = write ]; then
        rm -f "${d:?}/Makefile" "${d:?}/pkg-descr" "${d:?}/distinfo"
        rmdir "$d" 2> /dev/null || say "SKIP    $x: other files in it, left there"
        say "REMOVED $x: no library of the kind shared in deps.conf has it as its port"
        nnew=$((nnew + 1))
    else
        say "DIFF    $x: a port made here, but no library of the kind shared in deps.conf has it as its port"
        ndiff=$((ndiff + 1)); rc=1
    fi
done

case "$mode" in
    write) say "result: $nok ports of libraries, $nnew files written or removed, $nmiss missing ($spr/files)" ;;
    *) say "result: $nok ports of libraries, $ndiff differences, $nmiss missing ($spr/files)" ;;
esac
exit "$rc"
