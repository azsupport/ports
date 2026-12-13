#!/bin/sh
# check-tree.sh - check the ports of this overlay without building them, so that
# build.yml can run it before the FreeBSD VM: for every port of the tree
# (<category>/<port>/Makefile), make -V of PKGNAME, PKGORIGIN, BUILD_DEPENDS,
# LIB_DEPENDS, RUN_DEPENDS and IGNORE, with the official tree at the pinned commit
# as PORTSDIR and this tree as OVERLAYS. One line per port: OK (its package and the
# number of its dependencies), FAIL with the reason, IGNORE with the text of the
# port's IGNORE (shown, not a failure: it may come from the machine). FAIL:
#   - make fails (the error);
#   - PKGORIGIN is not the directory of the port (the builder and the dependencies
#     of the other ports name a port by its directory);
#   - a dependency names an origin that is neither a port of this tree nor one of
#     the official tree (<origin>/Makefile; a @flavor is left out);
#   - two ports have the same PKGNAME;
#   - a dependency on a port of this tree by a package pattern (<name>>=<version>:
#     <origin>, no @flavor) names another package than that of the port (its PKGBASE);
#   - the static tree of azbsd (aZ, 12.11.2026; the port azbsd/azbsd): a port whose
#     dependencies name a file of it (${AZBSD_STATIC}/...:azbsd/azbsd) without
#     AZBSD_STATIC_LIBS (the libraries of azbsd whose archives it links into its package,
#     whose content its azbsd_hash takes, or "none": it builds against that tree and its
#     package has no code of azbsd), one with AZBSD_STATIC_LIBS that names no such file,
#     or a name there that is no library of kind static of azbsd/azbsd/files/deps.conf
#     (tools/build.sh builds every other port without the archives of azbsd in its
#     chroot); AZBSD_HASH_LIBS (the static libraries whose interfaces its azbsd_hash
#     takes) without a dependency to build on azbsd/azbsd, or a name there that is no
#     library of kind static;
#   - a port a library (aZ, 26.11.2026): a dependency on azbsd/azbsd that names a file
#     of ${AZBSD_PREFIX} outside the static tree (a file of a library: its port is
#     azbsd/<lib>); a dependency on ${AZBSD_PREFIX}/bin/pkg-config, of any port (the
#     wrapper is no package any more: Mk/azbsd-pkg-config.mk writes it into the work
#     directory of the port); AZBSD_LIB (a library port: the name of its library) that is
#     no lib line of
#     deps.conf, or the same in two ports; an origin of AZBSD_HASH_OFFICIAL (the official
#     ports whose files count in its hash) that the official tree has not; and what
#     tools/azbsd-lib-ports.sh --check finds (the library ports are what it writes from
#     deps.conf: AZBSD_LIB_PORTS_WRITE=1 writes them); the cases of
#     tools/azbsd-shlibs-check.sh --test (the packages that need a library of azbsd
#     which no package of the repository has, a check of tools/build.sh);
#   - a file of the directory of another port its build reads (aZ, 12.11.2026) that
#     is not in its azbsd_hash: the paths of this tree that its makefiles of this tree name
#     from its own directory upward (${.CURDIR:H}..., ${.CURDIR}/..): the value make
#     gives the variable of such a line (so a line of a branch not taken does not
#     count), the expression itself in a line of a target; outside its directory,
#     Mk/ and tools/, and not under its MASTERDIR, FILESDIR, PATCHDIR or PKGDIR, nor
#     its DISTINFO_FILE, EXTRA_PATCHES, a makefile it reads or a file of its
#     AZBSD_HASH_FILES (tools/build.sh hashes all these): it names it in AZBSD_HASH_FILES,
#     which has to name files or directories of this tree; but the two files of xok
#     (below), read for nothing that goes into a package, and for a library port the files
#     of azbsd/azbsd/files (deps.conf, deps/, curl*): its part of them is in its
#     Makefile (AZBSD_LIB_CONF, AZBSD_LIB_FILES), which tools/azbsd-build.sh --lib
#     checks against them when it builds. A path a script of tools/
#     makes itself is not seen here (policy.xml next to the conf of
#     imagemagick-build.sh): the port names it in AZBSD_HASH_FILES too;
#   - a patch of its files/ that its build does not apply (12.12.2026: the patches of
#     security/acme.sh and benchmarks/iperf3, official ports with a FILESDIR of their own,
#     were in files/ and applied by nothing): a file patch-*, extra-patch-* or
#     extrapatch-* of <port>/files that is not in its EXTRA_PATCHES, is not a patch-* of
#     its PATCHDIR (the framework applies those: the files/ of the port itself, but
#     PATCHDIR is ${MASTERDIR}/files, the files/ of the official port for
#     Mk/azbsd-official.mk and of the master for a slave) and is not named by a
#     makefile of this tree the port reads, outside the comments (<OPT>_EXTRA_PATCHES, a
#     target that runs ${PATCH} on it): the port names it in EXTRA_PATCHES;
#   - a file of it without a line of aZsupport.com (aZ, 04.12.2026: the link in every
#     file of every port, a new one too): its Makefile in its header comment, the
#     lines at its top that begin with #; anywhere in its other makefiles (Makefile*,
#     *.mk), its pkg-* but pkg-descr and pkg-plist, and every file under files/, but
#     distinfo, JSON, a binary or empty file and those of the case of crlist() below.
#     The line is one of three forms (cr_own, cr_mod, cr_from below): a file written
#     here; a file of the FreeBSD ports changed here; a file of the FreeBSD ports as it
#     is or a patch of others ("From <its source>. Distributed by aZsupport.com, ...").
#     A comment in the syntax of the file (a patch: before its first header; a
#     pkg-message of UCL: inside its array, as create-manifest.sh drops its first and
#     last line), or a line of text at the end of a file shown as it is (pkg-help, a
#     pkg-message not of UCL); a document of markdown may end with the line of the
#     md documents of this tree (cr_md) instead. The same for every file of Mk/ and
#     Keywords/, and for the files of a directory that ports share (<category>/<dir>
#     with a Makefile.common and no Makefile, which their makefiles include:
#     textproc/manticore) as for those of a port (a FAIL line for each).
#
# Usage: sh tools/check-tree.sh <official tree>
#   <official tree>: a checkout of freebsd-ports at the pinned commit (Mk/ and the
#   Makefile of every port are enough). AZBSD_LIB_PORTS_WRITE=1: the library ports
#   written by tools/azbsd-lib-ports.sh --write instead of checked. MAKE: make on FreeBSD, else bmake (Linux:
#   apt-get install bmake). MAKE_CONF=<file>: the make.conf of the builder (the
#   variables of aZ's servers: JPEG_PORT, OPTIONS_UNSET, ...), read on FreeBSD and
#   on Linux alike; without it the ports see none (FreeBSD: not /etc/make.conf).
#   On Linux the ports see a FreeBSD 15.1 amd64 machine (OPSYS, OSVERSION, ARCH
#   and the like given to make).
# Exit status: 0 no FAIL, 1 a FAIL, 2 usage or setup error.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u

[ $# -eq 1 ] || { echo "usage: sh tools/check-tree.sh <official tree (freebsd-ports at the pinned commit)>" >&2; exit 2; }
off="$(cd "$1" 2>/dev/null && pwd)" || { echo "check-tree: no directory $1" >&2; exit 2; }
[ -f "$off/Mk/bsd.port.mk" ] || { echo "check-tree: $off has no Mk/bsd.port.mk: not a ports tree" >&2; exit 2; }
top="$(cd "$(dirname "$0")/.." && pwd)"
topr="$(cd "$top" && pwd -P)"
os="$(uname -s)"
if [ -z "${MAKE:-}" ]; then
    if [ "$os" = FreeBSD ]; then MAKE=make; else MAKE=bmake; fi
fi
command -v "$MAKE" > /dev/null 2>&1 || { echo "check-tree: no $MAKE (Linux: apt-get install bmake)" >&2; exit 2; }
mc=/dev/null
if [ -n "${MAKE_CONF:-}" ]; then
    mc="$(cd "$(dirname "$MAKE_CONF")" 2>/dev/null && pwd)/${MAKE_CONF##*/}"
    [ -f "$mc" ] || { echo "check-tree: no make.conf $MAKE_CONF" >&2; exit 2; }
fi
tmp="$(mktemp -d "${TMPDIR:-/tmp}/check-tree.XXXXXX")" || { echo "check-tree: no temporary directory" >&2; exit 2; }
# the files of the directories of other ports that a port reads for nothing of its
# package (not in its azbsd_hash):
#   azbsd/azbsd/files/deps.conf: AZBSD_DEPS_CONF of azbsd/azbsd/Makefile.common,
#     which the ports that include it read for its line "ports" only, the commit of the
#     official tree that tools/build.sh checks out (in the base of every azbsd_hash)
#   databases/mariadb1011-client/pkg-plist: databases/mariadb1011-server puts its lines
#     into its plist as @comment lines, which pkg leaves out of the package
xok="azbsd/azbsd/files/deps.conf databases/mariadb1011-client/pkg-plist"
# the line of a Makefile of a port written here, in its header comment (its first lines,
# those that begin with #), as this file has it in its own
copyright='# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)'
# the three forms of the line of aZsupport.com in a file of a port, of Mk/ and of Keywords/
# (one of them in the header comment of a Makefile): a file written here (cr_own, the
# text of the line above); a file of the FreeBSD ports changed here (cr_mod, the copyright
# of the changes alone); a file of the FreeBSD ports as it is ("From the FreeBSD ports
# (BSD-2-Clause)") or a patch of others (cr_from, an extended regular expression: "From
# Debian", "From upstream nginx (pull request 1941)"; no licence named, a patch has that
# of the project it patches): their copyright is not ours. cr_md: the link of the last
# line of a document of markdown of this tree (the sign of the copyright, then the link)
cr_own="${copyright#\# }"
cr_mod='Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)'
cr_from='From .+[.] Distributed by aZBSD[.]com, https://azbsd[.]com; aZsupport[.]com, https://azsupport[.]com'
cr_md='[aZBSD.com](https://azbsd.com), [aZsupport.com](https://azsupport.com)'
# the patches of the bundled curl (files/curl/*.patch of azbsd/azbsd): compared byte for byte with
# freebsd/curl/ of azsupport/php-src (tools/curl-sync-check.sh), so their heads go to aZBSD.com
# with those of the fork at the same moment (aZ, 12.12.2026 23:41: the copyright of aZBSD.com and
# aZsupport.com); until then the From line of aZsupport.com alone is theirs
cr_from_curl='From .+[.] Distributed by aZsupport[.]com, https://azsupport[.]com'
# the confs of the libraries: deps.conf (lib, take and needs lines) of azbsd/azbsd
dc="$top/azbsd/azbsd/files/deps.conf"
[ -f "$dc" ] || { echo "check-tree: no $dc (the confs of the libraries of azbsd)" >&2; exit 2; }
# dc_kind <name> <kind>: a lib line of deps.conf of that library whose kinds have <kind>
# (empty: any kind)
dc_kind() {
    awk -v n="$1" -v k="$2" '$1 == "lib" && $2 == n && (k == "" || ("," $4 ",") ~ ("," k ",")) { f = 1 } END { exit !f }' "$dc"
}
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' INT TERM
mkdir -p "$tmp/dbdir" "$tmp/wrk"

# The make of the ports: our tree as the overlay; no saved options of this machine
# (PORT_DBDIR empty), the work directories out of the trees. On Linux the include
# path of make has the Mk of the official tree (for <bsd.port.mk>), and the machine
# is the FreeBSD 15.1 amd64 of the VM; make.conf through __MAKE_CONF (FreeBSD's
# sys.mk reads it) and, on Linux, through a sys.mk of ours that reads it; AZBSD_BUILD=ports:
# its parts 1 and 3 (tools/make.conf.in), as in the builds.
set -- PORTSDIR="$off" OVERLAYS="$top" PORT_DBDIR="$tmp/dbdir" WRKDIRPREFIX="$tmp/wrk" __MAKE_CONF="$mc" AZBSD_BUILD=ports
if [ "$os" != FreeBSD ]; then
    mkdir -p "$tmp/mk"
    printf '%s\n' '# sys.mk of check-tree.sh: what the ports framework takes from the sys.mk of' \
        '# FreeBSD (the machine, the tools and their flags), then the make.conf of the builder' \
        'MACHINE=	amd64' 'MACHINE_ARCH=	amd64' 'MACHINE_CPUARCH=	amd64' \
        'AR?=	ar' 'CC?=	cc' 'CXX?=	c++' 'CPP?=	cpp' 'LD?=	ld' 'NM?=	nm' 'OBJCOPY?=	objcopy' 'RANLIB?=	ranlib' \
        'CFLAGS?=	-O2 -pipe' 'CXXFLAGS?=	${CFLAGS:N-std=*}' \
        '.if defined(__MAKE_CONF) && exists(${__MAKE_CONF})' '.include "${__MAKE_CONF}"' '.endif' > "$tmp/mk/sys.mk"
    set -- -m "$tmp/mk" -m "$off/Mk" "$@" OPSYS=FreeBSD OSVERSION=1501000 OSREL=15.1 _OSRELEASE=15.1-RELEASE \
        ARCH=amd64 UNAME_s=FreeBSD UNAME_r=15.1-RELEASE UNAME_p=amd64 UNAME_m=amd64 \
        CONFIGURE_MAX_CMD_LEN=262144 _SMP_CPUS=2
fi

nok=0; nfail=0; nign=0
say() { printf '%s\n' "$*"; }
# crlist <directory>: the files of a port that carry a line of aZsupport.com anywhere, one
# a line: its makefiles but its Makefile (its header is checked apart), its pkg-* but
# pkg-descr and pkg-plist, every file under files/; of Mk/ and Keywords/ every file; not
# distinfo, JSON, nor these:
#   sysutils/cpu-microcode-amd/files/LICENSE.amd-ucode: the licence of AMD that the
#     package installs (LICENSE_FILE), as AMD wrote it
crlist() {
    case "$1" in
    "$top"/Mk | "$top"/Keywords) find "$1" -type f ;;
    *)  for f in "$1"/Makefile?* "$1"/*.mk "$1"/pkg-*; do [ -f "$f" ] && printf '%s\n' "$f"; done
        [ -d "$1/files" ] && find "$1/files" -type f ;;
    esac | while IFS= read -r f; do
        case "${f##*/}" in distinfo | pkg-descr* | pkg-plist* | *.json) continue ;; esac
        case "${f#"$top"/}" in
        sysutils/cpu-microcode-amd/files/LICENSE.amd-ucode) continue ;;
        esac
        printf '%s\n' "$f"
    done
}
# nocr: of the files named on stdin those of text (not binary, not empty) without a line
# of aZsupport.com: cr_own, cr_mod or cr_from, or cr_md in a document of markdown
nocr() {
    tr '\n' '\0' | xargs -0 -r grep -l -I -e . -- 2> /dev/null | tr '\n' '\0' |
        xargs -0 -r grep -L -F -e "$cr_own" -e "$cr_mod" -- 2> /dev/null |
        while IFS= read -r f; do
            grep -q -E -e "$cr_from" -- "$f" && continue
            case "$f" in */azbsd/azbsd/files/curl/*.patch) grep -q -E -e "$cr_from_curl" -- "$f" && continue ;; esac
            case "$f" in *.md) grep -q -F -e "$cr_md" -- "$f" && continue ;; esac
            printf '%s\n' "$f"
        done
}
: > "$tmp/names"
: > "$tmp/pdeps"
: > "$tmp/libs"
for mk in "$top"/*/*/Makefile; do
    [ -f "$mk" ] || continue
    d="${mk%/Makefile}"; o="${d#"$top"/}"
    case "$o" in Mk/* | Templates/* | Keywords/* | tools/* | .github/* | work/* | packages/* | distfiles/* | portcache/*) continue ;; esac
    if ! "$MAKE" -C "$d" "$@" -V PKGNAME -V PKGORIGIN -V BUILD_DEPENDS -V LIB_DEPENDS -V RUN_DEPENDS \
        -V AZBSD_STATIC -V AZBSD_STATIC_LIBS -V .MAKE.MAKEFILES -V AZBSD_HASH_FILES \
        -V AZBSD_PREFIX -V AZBSD_LIB -V AZBSD_HASH_OFFICIAL -V AZBSD_HASH_LIBS -V PATCHDIR -V EXTRA_PATCHES \
        -V IGNORE > "$tmp/out" 2> "$tmp/err" < /dev/null; then
        say "FAIL $o: make: $(grep -v '^[[:space:]]*$' "$tmp/err" | tail -n 3 | tr '\n' ' ' | sed 's/ *$//')"
        nfail=$((nfail + 1)); continue
    fi
    pn="$(sed -n 1p "$tmp/out")"; po="$(sed -n 2p "$tmp/out")"
    bd="$(sed -n 3p "$tmp/out")"; ld="$(sed -n 4p "$tmp/out")"; rd="$(sed -n 5p "$tmp/out")"
    ast="$(sed -n 6p "$tmp/out")"; asl="$(sed -n 7p "$tmp/out")"; mkf="$(sed -n 8p "$tmp/out")"
    ahf="$(sed -n 9p "$tmp/out")"; apre="$(sed -n 10p "$tmp/out")"; alib="$(sed -n 11p "$tmp/out")"
    aoff="$(sed -n 12p "$tmp/out")"; ahl="$(sed -n 13p "$tmp/out")"
    pdir="$(sed -n 14p "$tmp/out")"; xpat="$(sed -n 15p "$tmp/out")"
    ign="$(sed -n '16,$p' "$tmp/out" | tr '\n' ' ' | sed 's/ *$//')"
    dr="$(cd "$d" && pwd -P)"
    why=""
    [ -n "$pn" ] || why="$why no PKGNAME;"
    [ "$po" = "$o" ] || why="$why PKGORIGIN is ${po:-empty}, not $o;"
    # the line of aZsupport.com: among the # lines at the top of its Makefile, anywhere in
    # its other files (crlist)
    awk -v a="$cr_own" -v b="$cr_mod" -v c="$cr_from" '!/^#/ { exit }
        index($0, a) || index($0, b) || $0 ~ c { f = 1; exit } END { exit !f }' "$mk" ||
        why="$why its Makefile has no line of aZsupport.com in its header comment (the # lines at its top): add the line \"$copyright\" there (a Makefile of the FreeBSD ports: cr_mod or cr_from of tools/check-tree.sh);"
    crlist "$d" | nocr > "$tmp/nocr"
    nol="$(while IFS= read -r f; do printf '%s ' "${f#"$d"/}"; done < "$tmp/nocr" | sed 's/ *$//')"
    [ -n "$nol" ] && why="$why files without a line of aZsupport.com (a comment with one of the forms cr_own, cr_mod, cr_from of tools/check-tree.sh): $nol;"
    # the origins of the dependencies: <what>:<origin>[@<flavor>][:<target>]
    nd=0; unknown=""
    for kind in BUILD LIB RUN; do
        case "$kind" in BUILD) deps="$bd" ;; LIB) deps="$ld" ;; RUN) deps="$rd" ;; esac
        for dep in $deps; do
            org="$(printf '%s\n' "$dep" | awk -F: '{ print $2 }' | sed 's/@.*//')"
            if [ -z "$org" ]; then unknown="$unknown $dep (${kind}_DEPENDS: no origin);"; continue; fi
            nd=$((nd + 1))
            # a package pattern (<name><op><version>) of a port of this tree, no @flavor:
            # its name is to be the PKGBASE of that port (checked after the loop)
            w="${dep%%:*}"
            case "$w" in
            *[\<\>=]*)
                case "$dep" in
                *@*) ;;
                *) [ -f "$top/$org/Makefile" ] && printf '%s %s %s %s\n' "$o" "$kind" "${w%%[<>=]*}" "$org" >> "$tmp/pdeps" ;;
                esac ;;
            esac
            if [ -f "$top/$org/Makefile" ] || [ -f "$off/$org/Makefile" ]; then continue; fi
            case " $unknown " in *" $org ("*) ;; *) unknown="$unknown $org (${kind}_DEPENDS);" ;; esac
        done
    done
    [ -n "$unknown" ] && why="$why origins neither of this tree nor of the official one:$unknown"
    # the static tree of azbsd (azbsd/azbsd): AZBSD_STATIC_LIBS when a dependency
    # names a file of it, only then
    if [ -n "$ast" ]; then
        sfiles="$(for dep in $bd $ld $rd; do case "$dep" in "$ast"/*:azbsd/azbsd|"$ast"/*:azbsd/azbsd:*|"$ast"/*:azbsd/azbsd@*) echo "${dep%%:*}" ;; esac; done | sort -u | tr '\n' ' ' | sed 's/ $//')"
        if [ -n "$sfiles" ] && [ -z "$asl" ]; then
            why="$why it names the static tree of azbsd ($sfiles) without AZBSD_STATIC_LIBS (the libraries of azbsd whose archives its package takes, or none);"
        elif [ -z "$sfiles" ] && [ -n "$asl" ]; then
            why="$why AZBSD_STATIC_LIBS ($asl) without a dependency on a file of the static tree of azbsd ($ast);"
        fi
        for l in $asl; do
            [ "$l" = none ] && continue
            dc_kind "$l" static || why="$why AZBSD_STATIC_LIBS names $l, no library of kind static of azbsd/azbsd/files/deps.conf;"
        done
    fi
    # AZBSD_HASH_LIBS: the static libraries whose interfaces its hash takes, with a dependency
    # to build on azbsd/azbsd (the shared ones go by the library ports it depends on)
    if [ -n "$ahl" ]; then
        sdep=0
        for dep in $bd $ld; do
            case "$dep" in *:azbsd/azbsd|*:azbsd/azbsd:*|*:azbsd/azbsd@*) sdep=1; break ;; esac
        done
        [ "$sdep" = 1 ] || why="$why AZBSD_HASH_LIBS ($ahl) without a dependency to build on azbsd/azbsd: it names libraries of the static tree only, a shared library goes by a dependency on its port azbsd/<lib>;"
        for l in $ahl; do
            dc_kind "$l" static || why="$why AZBSD_HASH_LIBS names $l, no library of kind static of azbsd/azbsd/files/deps.conf;"
        done
    fi
    # the pkg-config of the shared tree is no package (Mk/azbsd-pkg-config.mk writes it into
    # the work directory of the port); azbsd/azbsd has the static tree only, each
    # library of the shared tree its port azbsd/<lib>
    if [ -n "$apre" ]; then
        pcd="$(for dep in $bd $ld $rd; do [ "${dep%%:*}" = "$apre/bin/pkg-config" ] && echo "$dep"; done | sort -u | tr '\n' ' ' | sed 's/ $//')"
        [ -z "$pcd" ] || why="$why $pcd: the wrapper is gone: include Mk/azbsd-pkg-config.mk;"
        wdeps="$(for dep in $bd $ld $rd; do
            w="${dep%%:*}"; org="$(printf '%s\n' "$dep" | awk -F: '{ print $2 }' | sed 's/@.*//')"
            [ "$org" = azbsd/azbsd ] || continue
            case "$w" in
                "$ast"/* | "$apre"/bin/pkg-config) ;;
                "$apre"/*) echo "$w (not of the static tree: a file of a library is of its port azbsd/<lib>)" ;;
            esac
        done | sort -u | tr '\n' ';' | sed 's/;$//; s/;/; /g')"
        [ -z "$wdeps" ] || why="$why dependencies on azbsd/azbsd, which has the static tree only: $wdeps;"
    fi
    # a library port: its library a lib line of deps.conf; the official ports of
    # AZBSD_HASH_OFFICIAL in the official tree
    if [ -n "$alib" ]; then
        dc_kind "$alib" "" || why="$why AZBSD_LIB=$alib, no lib line of azbsd/azbsd/files/deps.conf;"
        printf '%s %s\n' "$alib" "$o" >> "$tmp/libs"
    fi
    for x in $aoff; do
        [ -f "$off/${x%%@*}/Makefile" ] || why="$why AZBSD_HASH_OFFICIAL names $x, which the official tree has not;"
    done
    # the patches of its files/ that its build applies: in EXTRA_PATCHES (<file>[:-p<n>]),
    # a patch-* of its PATCHDIR, or named by a makefile of this tree it reads (comments
    # left out; the last part of a path in it, a variable there matching anything:
    # ${FILESDIR}/extra-patch-zstd-${p} of the .for of www/nginx, a word with "patch")
    if [ -d "$d/files" ]; then
        pdr="$(realpath "$pdir" 2> /dev/null)"
        for x in $xpat; do realpath "${x%%:-p[0-9]*}" 2> /dev/null; done > "$tmp/xpat"
        for x in $mkf; do
            case "$x" in /*) ;; *) x="$d/$x" ;; esac
            x="$(realpath "$x" 2> /dev/null)" || continue
            case "$x" in "$topr"/*) sed 's/#.*//' "$x" ;; esac
        done 2> /dev/null | tr -c 'A-Za-z0-9_.+/${}()-' '\n' | sed -E 's/\$\{[^}]*\}/*/g; s/\$\([^)]*\)/*/g; s#.*/##' |
            grep 'patch' | LC_ALL=C sort -u > "$tmp/xnamed"
        unp=""
        for f in "$d"/files/patch-* "$d"/files/extra-patch-* "$d"/files/extrapatch-*; do
            [ -f "$f" ] || continue
            n="${f##*/}"
            case "$n" in *.orig | *.rej | *~ | *,v) continue ;; esac
            r="$(realpath "$f")"
            grep -q -x -F -e "$r" "$tmp/xpat" && continue
            case "$n" in patch-*) [ "$pdr" = "$dr/files" ] && continue ;; esac
            named=""
            while IFS= read -r w; do
                # shellcheck disable=SC2254
                case "$n" in $w) named=1; break ;; esac
            done < "$tmp/xnamed"
            [ -n "$named" ] && continue
            unp="$unp files/$n"
        done
        [ -n "$unp" ] && why="$why patches of its files/ that its build does not apply:$unp (its PATCHDIR is ${pdir:-none}, whose patch-* alone the framework applies, the files/ of the official port or of the master for Mk/azsupport-official.mk and a slave): name them in EXTRA_PATCHES (\${.CURDIR}/files/<name>), as ftp/vsftpd-ext and security/sudo do;"
    fi
    # the files of the directories of other ports it reads: the variables (but those
    # tools/build.sh hashes anyway) and the expressions of target lines of its makefiles
    # of this tree that name a path from its directory upward
    : > "$tmp/xv"
    for f in $mkf; do
        # the Makefile of the port: relative to its directory
        case "$f" in /*) ;; *) f="$d/$f" ;; esac
        f="$(realpath "$f" 2> /dev/null)" || continue
        case "$f" in "$topr"/*) ;; *) continue ;; esac
        awk '{ while (/\\$/ && (getline n) > 0) { sub(/\\$/, "", $0); $0 = $0 " " n } sub(/#.*/, "") }
            !/\$\{\.CURDIR(:H)+\}|\$\{\.CURDIR\}\/\.\./ { next }
            /^[ \t]*\./ { next }
            match($0, /^[ \t]*[A-Za-z0-9_.]+[ \t]*[?:!+]?=/) {
                v = substr($0, RSTART, RLENGTH); sub(/[ \t]*[?:!+]?=$/, "", v); gsub(/[ \t]/, "", v)
                if (v !~ /^(MASTERDIR|FILESDIR|PATCHDIR|PKGDIR|DISTINFO_FILE|EXTRA_PATCHES|AZBSD_HASH_FILES)$/) print "v", v
                next
            }
            { l = $0
              while (match(l, /\$\{\.CURDIR(:H)+\}[^ \t"'"'"';]*|\$\{\.CURDIR\}\/\.\.[^ \t"'"'"';]*/)) {
                  print "e", substr(l, RSTART, RLENGTH); l = substr(l, RSTART + RLENGTH) } }' "$f"
    done | sort -u > "$tmp/xv"
    if [ -s "$tmp/xv" ]; then
        # shellcheck disable=SC2030
        if (set -f; while read -r _ x; do set -- "$@" -V "$x"; done < "$tmp/xv"
            exec "$MAKE" -C "$d" "$@" -V MASTERDIR -V FILESDIR -V PATCHDIR -V PKGDIR -V DISTINFO_FILE -V EXTRA_PATCHES \
                -V AZBSD_HASH_FILES) > "$tmp/xout" 2> "$tmp/xerr" < /dev/null; then
            nx="$(wc -l < "$tmp/xv" | tr -d ' ')"
            # the paths the port has in its hash: directories (MASTERDIR, FILESDIR, PATCHDIR,
            # PKGDIR, those of AZBSD_HASH_FILES) and files (the rest)
            sed -n "$((nx + 1)),$((nx + 7))p" "$tmp/xout" | tr -s ' \t' '\n\n' | sed 's/:-p[0-9]*$//' | grep . |
                while read -r x; do realpath "$x" 2> /dev/null; done > "$tmp/xin"
            for x in $mkf; do case "$x" in /*) ;; *) x="$d/$x" ;; esac; realpath "$x" 2> /dev/null; done >> "$tmp/xin"
            sed -n "1,${nx}p" "$tmp/xout" | paste -d '|' "$tmp/xv" - | while IFS='|' read -r wx vals; do
                for x in $vals; do
                    x="${x#*=}"; x="${x%%:-p[0-9]*}"
                    case "$x" in /*) ;; *) continue ;; esac
                    r="$(realpath "$x" 2> /dev/null)" || continue
                    case "$r" in "$dr" | "$dr"/* | "$topr"/Mk | "$topr"/Mk/* | "$topr"/tools | "$topr"/tools/*) continue ;; "$topr"/*) ;; *) continue ;; esac
                    case " $xok " in *" ${r#"$topr"/} "*) continue ;; esac
                    # a library port: the confs of the libraries (its part of them in its Makefile)
                    if [ -n "$alib" ]; then
                        case "$r" in "$topr"/azbsd/azbsd/files | "$topr"/azbsd/azbsd/files/*) continue ;; esac
                    fi
                    ok=0
                    while read -r c; do
                        case "$r" in "$c" | "$c"/*) ok=1; break ;; esac
                    done < "$tmp/xin"
                    [ "$ok" = 1 ] || echo "${r#"$topr"/} (${wx#* })"
                done
            done | sort -u > "$tmp/xbad"
            if [ -s "$tmp/xbad" ]; then
                why="$why it reads files of the directory of another port that are not in its azbsd_hash (AZBSD_HASH_FILES): $(tr '\n' ' ' < "$tmp/xbad" | sed 's/ $//');"
            fi
        else
            why="$why make -V of the paths of other ports its makefiles name failed: $(grep . "$tmp/xerr" | tail -n 1);"
        fi
    fi
    # AZBSD_HASH_FILES: files or directories of this tree
    for x in $ahf; do
        r="$(realpath "$x" 2> /dev/null)" || { why="$why AZBSD_HASH_FILES names $x, which is not there;"; continue; }
        case "$r" in "$topr"/*) ;; *) why="$why AZBSD_HASH_FILES names $x, not a file of this tree;" ;; esac
    done
    # stderr of a make that worked: warnings of the framework, shown with the port
    warn="$(grep -v '^[[:space:]]*$' "$tmp/err" | head -n 2 | tr '\n' ' ' | sed 's/ *$//')"
    if [ -n "$why" ]; then
        say "FAIL $o: $(printf '%s' "${why# }" | sed 's/;$//')"
        nfail=$((nfail + 1))
    elif [ -n "$ign" ]; then
        say "IGNORE $o: $pn: $ign"
        nign=$((nign + 1))
    else
        say "OK   $o: $pn, $nd dependencies${warn:+ (make said: $warn)}"
        nok=$((nok + 1))
    fi
    [ -n "$pn" ] && printf '%s %s\n' "$pn" "$o" >> "$tmp/names"
done
# the line of aZsupport.com in every file of Mk/ and Keywords/ of this tree, and in the
# files of a directory that ports share (<category>/<dir> with a Makefile.common and no
# Makefile: their makefiles include it; textproc/manticore), as in those of a port
{
    echo "$top/Mk"; echo "$top/Keywords"
    for c in "$top"/*/*/Makefile.common; do
        [ -f "$c" ] && [ ! -f "${c%/*}/Makefile" ] && echo "${c%/*}"
    done
} > "$tmp/crdirs"
while IFS= read -r x; do
    [ -d "$x" ] || continue
    crlist "$x" | nocr > "$tmp/nocr"
    while IFS= read -r f; do
        say "FAIL ${f#"$top"/}: no line of aZsupport.com (a comment with one of the forms cr_own, cr_mod, cr_from of tools/check-tree.sh)"
        nfail=$((nfail + 1))
    done < "$tmp/nocr"
done < "$tmp/crdirs"
# the same PKGNAME for two ports
for pn in $(awk '{ print $1 }' "$tmp/names" | sort | uniq -d); do
    say "FAIL $pn: the PKGNAME of $(awk -v n="$pn" '$1 == n { print $2 }' "$tmp/names" | tr '\n' ' ' | sed 's/ *$//')"
    nfail=$((nfail + 1))
done
# a dependency on a port of this tree by a package pattern: the name of the pattern is
# the PKGBASE of that port (the depends of bsd.port.mk ask pkg for the pattern; another
# name is a dependency that the build does not find installed: aZ, 21.11.2026, the
# packages renamed with the version first)
while read -r po_ kind_ name_ org_; do
    pn_="$(awk -v o="$org_" '$2 == o { print $1; exit }' "$tmp/names")"
    [ -n "$pn_" ] || continue
    case "$name_" in *[\*\?\[]*) continue ;; esac
    [ "$name_" = "${pn_%-*}" ] && continue
    say "FAIL $po_: ${kind_}_DEPENDS names the package $name_ of $org_, whose package is ${pn_%-*}"
    nfail=$((nfail + 1))
done < "$tmp/pdeps"
# one port a library (AZBSD_LIB): tools/build.sh takes the interface of a library by its port
for l in $(awk '{ print $1 }' "$tmp/libs" | sort | uniq -d); do
    say "FAIL $l: AZBSD_LIB of $(awk -v l="$l" '$1 == l { print $2 }' "$tmp/libs" | tr '\n' ' ' | sed 's/ *$//'): one port a library"
    nfail=$((nfail + 1))
done
# the library ports as tools/azbsd-lib-ports.sh writes them from deps.conf, curl-deps.conf and
# the official tree (the same make as above; AZBSD_LIB_PORTS_WRITE=1: written, not checked)
if [ -f "$top/tools/azbsd-lib-ports.sh" ]; then
    lpm=--check
    case "${AZBSD_LIB_PORTS_WRITE:-}" in ''|0) ;; *) lpm=--write ;; esac
    MAKE="$MAKE" sh "$top/tools/azbsd-lib-ports.sh" "$lpm" "$off" "$@" < /dev/null > "$tmp/libports" 2>&1
    lprc=$?
    sed 's/^/  azbsd-lib-ports: /' "$tmp/libports"
    if [ "$lprc" != 0 ]; then
        say "FAIL azbsd-lib-ports: sh tools/azbsd-lib-ports.sh $lpm (exit $lprc): the library ports are not what it writes from deps.conf (AZBSD_LIB_PORTS_WRITE=1 writes them)"
        nfail=$((nfail + 1))
    fi
else
    say "SKIP azbsd-lib-ports: no tools/azbsd-lib-ports.sh"
fi
# the check of tools/build.sh of the packages that need a shared library of azbsd which no
# package of the repository has (tools/azbsd-shlibs-check.sh): its cases
if [ -f "$top/tools/azbsd-shlibs-check.sh" ]; then
    if sh "$top/tools/azbsd-shlibs-check.sh" --test > "$tmp/shlibs" 2>&1; then
        nok=$((nok + 1))
    else
        sed 's/^/  azbsd-shlibs-check: /' "$tmp/shlibs"
        say "FAIL azbsd-shlibs-check: sh tools/azbsd-shlibs-check.sh --test: $(grep -c '^FAIL' "$tmp/shlibs") of its cases failed"
        nfail=$((nfail + 1))
    fi
fi
n="$(wc -l < "$tmp/names" | tr -d ' ')"
[ "$n" -gt 0 ] || [ "$nfail" -gt 0 ] || { say "FAIL no port in $top (<category>/<port>/Makefile)"; nfail=1; }
say "result: $nok ok, $nfail failed, $nign ignored ($MAKE, $os; the official tree $off)"
[ "$nfail" = 0 ] || exit 1
exit 0
