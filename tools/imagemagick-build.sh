#!/bin/sh
# imagemagick-build.sh - build ImageMagick 6 and 7 for the video sites (the "im"
# lines of graphics/ImageMagick7/files/imagemagick.conf; the packages ImageMagick6
# and ImageMagick7 of the ports graphics/ImageMagick6 and graphics/ImageMagick7, in
# the place of the official ones, and ImageMagick67 of graphics/ImageMagick67 with
# both, which conflict with each other): programs in /usr/local/bin, those of
# ImageMagick 6 with the suffix AZSUPPORT_IM6_SUFFIX (none in ImageMagick6, 6 in
# ImageMagick67, next to ImageMagick 7: convert6, identify6...),
# with only the formats listed there (see the head of that file for which and why),
# linking their own shared libraries and those of azsupport, /usr/local/azsupport/lib
# (installed first: the packages azsupport-<name> of their ports), with that run path, and
# fontconfig of /usr/local/lib (x11-fonts/fontconfig): our ports link each other's shared
# libraries (aZ, 10.11.2026).
#
# Moved from tools/build-imagemagick.sh of https://github.com/azsupport/php-src
# (08.11.2026); here each ImageMagick is built by its own port.
#
# Usage (FreeBSD; the ports graphics/ImageMagick6 and graphics/ImageMagick7 run
# it in their post-fetch and do-build, each with its name, graphics/ImageMagick67
# with each name, AZSUPPORT_IM6_SUFFIX=6 and a stage of each, AZSUPPORT_STAGEDIR):
#   sh tools/imagemagick-build.sh --tools             install the build tools (pkg)
#   sh tools/imagemagick-build.sh --fetch [<name>]    fetch the distfiles of the
#                                                     official port into AZSUPPORT_DISTDIR
#   sh tools/imagemagick-build.sh [<name>]            build one ImageMagick
#                                                     (imagemagick6, imagemagick7),
#                                                     without a name both
#
# The conf and the policy: AZSUPPORT_IM_CONF (default graphics/ImageMagick7/files/
# imagemagick.conf, the policy.xml next to it, one copy for both); the patches of
# an ImageMagick: graphics/ImageMagick<6|7>/files/<name>-*.patch; the ports commit:
# AZSUPPORT_DEPS_CONF (deps.conf of azsupport/azsupport). AZSUPPORT_STAGEDIR: the stage of the one built
# (default AZSUPPORT_WORK/stage/ImageMagick<6|7>).
#
# As azsupport-build.sh: for every im line the ports framework fetches the
# distfiles of the port at the ports commit of azsupport/azsupport/files/deps.conf, checks them
# against its distinfo, extracts them and applies the port's patches (make
# patch); this script then builds the source tree with its own options. A take
# line gives a new upstream release instead (with the port's patches, or those of
# graphics/ImageMagick<6|7>/files/deps/<name>-<version>/). Each ImageMagick is
# built with --enable-shared --disable-static, coders built in, against the shared
# libraries of AZSUPPORT_PREFIX (default /usr/local/azsupport; run path AZSUPPORT_PREFIX/lib),
# fontconfig of /usr/local/lib (x11-fonts/fontconfig, found by the ldconfig hints) and the
# base system, nothing of the static tree, with the prefix /usr/local and the
# libdir AZSUPPORT_PREFIX/lib, and installed into a stage directory first; what it keeps
# then goes to the stage of its package, AZSUPPORT_STAGE/ImageMagick<6|7> (default
# AZSUPPORT_WORK/stage/...): its programs (PIE) in /usr/local/bin (ImageMagick 7: magick
# and the usual names linked to it; ImageMagick 6: the usual names with
# AZSUPPORT_IM6_SUFFIX at the end, convert6, identify6... in ImageMagick67), etc/ImageMagick-<6|7>/ (its configuration, with the
# policy graphics/ImageMagick7/files/policy.xml), share/ImageMagick-<6|7>/ and
# share/licenses/ImageMagick<6|7>/ of /usr/local, and its libraries
# (libMagickCore, libMagickWand) with lib/ImageMagick-<version>/ (configure.xml) in
# /usr/local/azsupport/lib; the prefix stays /usr/local, so the libraries read the
# configuration, the policy and the share files of the package
# (/usr/local/etc/ImageMagick-<6|7>). ImageMagick 7 also keeps its headers, .pc
# files and bin/MagickWand-config, bin/MagickCore-config (the link line with the
# run path) in /usr/local/azsupport, for imagick of the PHP packages (pkg mode, phpize
# against /usr/local/azsupport), which links the same libraries; no Magick++. And it is
# built static first, from a copy of the same patched source, for the static
# imagick of PHP built on a server: its static libraries, headers and .pc files in
# the static tree, /usr/local/azsupport/static (lib, include/ImageMagick-7,
# lib/pkgconfig), with bin/MagickWand-config and bin/MagickCore-config there
# printing the static link line (the ports links a test program with them as
# imagick does, once installed). fontconfig takes its configuration and fonts from
# the system (/usr/local/etc/fonts, /usr/local/share/fonts; its cache
# /var/db/fontconfig), as the port does. The work directory is AZSUPPORT_WORK/imagemagick
# (default /var/tmp/azsupport-work/imagemagick). Results go to imagemagick-results/
# (summary.txt with a line for the shared libraries, imagemagick<6|7>-so; one log
# per ImageMagick, <name>.VERSIONS, shared.txt: the SONAME, run path and libraries
# of each shared library).
# tools/imagemagick-test.sh tests them, once installed.
#
# Compiler flags as for PHP, the libraries and FFmpeg: CPUTYPE and CFLAGS of
# /etc/make.conf with the protections of tools/make.conf.in (-fstack-protector-strong,
# -fstack-clash-protection, -D_FORTIFY_SOURCE=2) and -fno-strict-aliasing (and
# -fPIC: the libraries of ImageMagick 7 go into libphp.so and imagick.so); AZSUPPORT_CPUTYPE and
# AZSUPPORT_CFLAGS (the inputs of the workflow azsupport.yml) win over make.conf (MAKE_CONF,
# default /etc/make.conf); without either: x86-64-v3 and -O3 -pipe. The
# programs: PIE, RELRO and BIND_NOW; the shared libraries: RELRO and BIND_NOW.
#
# Exit status: 0 everything built, 1 an ImageMagick failed, the libraries are not
# there, or this CPU cannot run the level, 2 usage.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
# A build as from a shell. The make of the port that runs this script leaves its
# MAKEFLAGS in the environment: its command line and the variables the framework
# hands to sub-makes (.MAKEFLAGS of bsd.port.mk: ARCH=amd64, OPSYS, OSVERSION, ...),
# which every gmake here would take as variables of its own command line, above
# those of the Makefiles: FFmpeg's ARCH=x86 became ARCH=amd64, so no x86 object
# was built (ld: undefined symbol ff_bwdif_init_x86 ..., 08.11.2026).
unset MAKEFLAGS MFLAGS MAKELEVEL __MKLVL__
tools="$(cd "$(dirname "$0")" && pwd)"
conf="${AZSUPPORT_IM_CONF:-$tools/../graphics/ImageMagick7/files/imagemagick.conf}"
policy="$(dirname "$conf")/policy.xml"
deps_conf="${AZSUPPORT_DEPS_CONF:-$tools/../azsupport/azsupport/files/deps.conf}"
A="${AZSUPPORT_PREFIX:-/usr/local/azsupport}"
# the static tree of azsupport (the package azsupport: the static imagick of PHP built
# on a server); the shared libraries are those of $A itself (lib, include, lib/pkgconfig, bin:
# a package azsupport-<name> each), fontconfig that of /usr/local (the package fontconfig)
S="$A/static"
I=/usr/local
work="${AZSUPPORT_WORK:-/var/tmp/azsupport-work}/imagemagick"
stage="${AZSUPPORT_STAGE:-${AZSUPPORT_WORK:-/var/tmp/azsupport-work}/stage}"
res="${AZSUPPORT_RESULTS:-$(pwd)/imagemagick-results}"
ports="${PORTSDIR:-/usr/ports}"
distdir="${AZSUPPORT_DISTDIR:-$work/distfiles}"
takedist="${AZSUPPORT_TAKE_DISTFILES:-$(pwd)/distfiles}"
# root_of <6|7>: the stage of that ImageMagick (its files at their paths)
root_of() { if [ -n "${AZSUPPORT_STAGEDIR:-}" ]; then echo "$AZSUPPORT_STAGEDIR"; else echo "$stage/ImageMagick$1"; fi; }
# the suffix of the programs of ImageMagick 6 (--program-suffix): none for the
# package ImageMagick6 (convert, identify...), 6 for ImageMagick67, where they are
# next to those of ImageMagick 7 (convert6, identify6...; aZ, 14.11.2026)
s6="${AZSUPPORT_IM6_SUFFIX:-}"
case "$s6" in *[!0-9A-Za-z_-]*) echo "imagemagick-build: AZSUPPORT_IM6_SUFFIX=$s6: letters, digits, - and _ only" >&2; exit 2 ;; esac
# AZSUPPORT_IM_PART: what of the build goes into the stage (aZ, 14.11.2026: the libraries in
# packages of their own, which the programs and imagick of PHP depend on): lib, the
# libraries with their headers, .pc files, config scripts, configuration (the policy),
# share files, licences and VERSIONS, ImageMagick 7 also its static build (the ports
# graphics/libimagemagick6 and graphics/libimagemagick7); bin, the programs only (the
# ports graphics/ImageMagick6, ImageMagick7 and ImageMagick67, which depend on those);
# all (default), both
part="${AZSUPPORT_IM_PART:-all}"
case "$part" in lib|bin|all) ;; *) echo "imagemagick-build: AZSUPPORT_IM_PART=$part: lib, bin or all" >&2; exit 2 ;; esac
ncpu="$(sysctl -n hw.ncpu 2>/dev/null || echo 2)"
major="$(uname -r | cut -d. -f1)"

if [ "${1:-}" = "--tools" ]; then
    pkgs="git gmake perl5 pkgconf python3"
    # shellcheck disable=SC2086
    env ASSUME_ALWAYS_YES=yes pkg install -y $pkgs
    rc=$?
    for t in $pkgs; do pkg info -e "$t" || echo "imagemagick-build: package $t is not installed"; done
    exit $rc
fi
[ -f "$conf" ] || { echo "imagemagick-build: no $conf (AZSUPPORT_IM_CONF: imagemagick.conf of graphics/ImageMagick7/files)" >&2; exit 2; }
[ -f "$deps_conf" ] || { echo "imagemagick-build: no $deps_conf (AZSUPPORT_DEPS_CONF: deps.conf of the port azsupport/azsupport)" >&2; exit 2; }

say() { printf '[imagemagick-build %s] %s\n' "$(date '+%H:%M:%S')" "$*"; }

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

cputype="${AZSUPPORT_CPUTYPE:-$(mc_get CPUTYPE)}"
cputype="${cputype:-x86-64-v3}"
opt="${AZSUPPORT_CFLAGS:-$(mc_get CFLAGS)}"
# shellcheck disable=SC2086
opt="$(printf '%s\n' ${opt:--O3 -pipe} | grep -v -e '^-march=' -e '^-fPIC$' | tr '\n' ' ' | sed 's/ *$//')"
# the compiler of the port (Mk/bsd.overlay.mk: clang of devel/llvm<N>, AZSUPPORT_TOOLCHAIN_ENV),
# the cc of the base system without it
export CC="${AZSUPPORT_CC:-cc}" CXX="${AZSUPPORT_CXX:-c++}"
export CFLAGS="$opt -march=$cputype -fstack-protector-strong -fstack-clash-protection -fno-delete-null-pointer-checks -Wformat -Wformat-security -D_FORTIFY_SOURCE=2 -fno-strict-aliasing -fPIC"
export CXXFLAGS="$CFLAGS"
export CPPFLAGS="-I$S/include"
export LDFLAGS="-L$S/lib"
# pkg-config with --static (only static libraries): the libraries of the static tree,
# then the base system
mkdir -p "$work/bin"
printf '%s\n' '#!/bin/sh' 'exec pkgconf --static "$@"' > "$work/bin/pkg-config"
chmod +x "$work/bin/pkg-config"
export PKG_CONFIG="$work/bin/pkg-config"
export PKG_CONFIG_LIBDIR="$S/lib/pkgconfig:/usr/libdata/pkgconfig"
unset PKG_CONFIG_PATH
export PATH="$work/bin:$PATH"

ports_commit="$(awk '$1 == "ports" { print $2 }' "$deps_conf")"
ims_all="$(awk '$1 == "im" { print $2 }' "$conf")"
port_of() { awk -v n="$1" '$1 == "im" && $2 == n { print $3 }' "$conf"; }
take_of() { awk -v n="$1" '$1 == "take" && $2 == n { print $3, $4, $5, $6 }' "$conf"; }
# conf_opts <key>: the options of the lines with that first word (configure, configure6, configure7)
conf_opts() { awk -v k="$1" '$1 == k { for (i = 2; i <= NF; i++) print $i }' "$conf"; }

# The official tree PORTSDIR has to be at the commit of deps.conf (as in
# azsupport-build.sh); it is only read here, never changed.
ports_check() {
    [ -f "$ports/Mk/bsd.port.mk" ] || { echo "imagemagick-build: no ports tree in $ports (PORTSDIR)" >&2; return 1; }
    h="$(git -C "$ports" rev-parse HEAD 2>/dev/null)"
    if [ -z "$h" ]; then
        echo "imagemagick-build: $ports is not a git checkout: taken for freebsd-ports $ports_commit of deps.conf" >&2
        return 0
    fi
    [ "$h" = "$ports_commit" ] && return 0
    echo "imagemagick-build: $ports is at $h, deps.conf has $ports_commit: build with the tree at that commit" >&2
    return 1
}
# the ImageMagick ports in their flavor without X11
# JPEG_PORT as in make.conf of the servers: the ports with USES=jpeg (gd, ImageMagick) take mozjpeg.
# A make of its own, as from a shell: nothing of the make of the port that runs this
# script (MAKEFLAGS: its command line, its job server) reaches the official port.
pmake() {
    p="$1"; shift
    env -u MAKEFLAGS -u MFLAGS -u __MKLVL__ make -C "$ports/$p" BATCH=yes NO_DEPENDS=yes \
        DISABLE_VULNERABILITIES=yes JPEG_PORT=graphics/mozjpeg FLAVOR=nox11 \
        PORTSDIR="$ports" WRKDIRPREFIX="$work/wrk" DISTDIR="$distdir" "$@"
}

fix_guess() {
    find "$1" \( -name config.guess -o -name config.sub \) -type f | while IFS= read -r f; do
        cp "$ports/Templates/${f##*/}" "$f" && chmod a+rx "$f"
    done
}

# pc_add <file.pc> <Libs|Libs.private> <-lname>...: add to that line of a .pc file the
# libraries it does not name yet (as in azsupport-build.sh)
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

# config_wrap <name> <pc module> <tree> <static|shared> [<bin directory>]:
# <tree>/bin/<name> (or <bin directory>/<name>) of ImageMagick (in the stage of the
# package), printing the link line from the .pc files of that tree: static, the
# static link line; shared, the libraries with their run path <tree>/lib. The scripts
# of ImageMagick give neither (they read the .pc files where make install put them,
# and print no run path); imagick of PHP runs MagickWand-config.
config_wrap() {
    if [ "$4" = static ]; then
        what='static libraries, so --libs gives the static link line'
        libs="exec /usr/local/bin/pkgconf --static --libs $2"
    else
        what="shared libraries, so --libs gives them with the run path $3/lib"
        libs="l=\"\$(/usr/local/bin/pkgconf --libs $2)\" || exit 1; echo \"\$l -Wl,-rpath,$3/lib\""
    fi
    cb_="${5:-$3/bin}"
    cat > "$root$cb_/$1" <<EOF
#!/bin/sh
# $1 of ImageMagick ($2) in $3 (tools/imagemagick-build.sh of
# https://github.com/azsupport/ports): $what, from the .pc files of $3.
PKG_CONFIG_LIBDIR='$3/lib/pkgconfig:/usr/libdata/pkgconfig'
export PKG_CONFIG_LIBDIR
unset PKG_CONFIG_PATH
case "\${1:-}" in
    --cflags|--cppflags) exec /usr/local/bin/pkgconf --cflags $2 ;;
    --libs|--ldflags) $libs ;;
    --prefix|--exec-prefix) echo '$3' ;;
    --version) exec /usr/local/bin/pkgconf --modversion $2 ;;
    *) echo "Usage: $1 [--cflags] [--cppflags] [--exec-prefix] [--ldflags] [--libs] [--prefix] [--version]" >&2; exit 1 ;;
esac
EOF
    chmod 755 "$root$cb_/$1"
}

# b_im_shared <name> <source> <6|7>: ImageMagick with shared libraries, the build of
# the package: its libraries against the shared libraries of azsupport, with the run path
# $A/lib, in a subshell with an environment of its own (nothing of the static tree
# $S), and its programs (PIE, RELRO, BIND_NOW; stripped) linking them (our ports link
# each other's shared libraries: aZ, 10.11.2026; the compiler leaves -pie out of the
# link of a library, as with the PIE of the ports). Installed into a stage directory
# of its own; into the stage of the package: the programs (ImageMagick 7: magick and
# the usual names linked to it; ImageMagick 6: the usual names, with AZSUPPORT_IM6_SUFFIX at the end),
# etc/ImageMagick-<6|7>/ with our policy, share/ImageMagick-<6|7>/ in /usr/local, and
# the libraries with lib/ImageMagick-<version>/ (configure.xml) in $A/lib;
# ImageMagick 7 also its headers, .pc files and config scripts there, for imagick
# of the PHP packages (pkg mode). Not conjure: it runs MSL scripts, which need libxml2.
b_im_shared() {
    n="$1"; v="$3"
    sst="$work/stage-$n-shared"
    rm -rf "$sst"
    # the .pc files of the shared libraries, <package>:<file>
    for e in azsupport-png:"$A/lib/pkgconfig/libpng16.pc" azsupport-mozjpeg:"$A/lib/pkgconfig/libjpeg.pc" \
        azsupport-webp:"$A/lib/pkgconfig/libwebp.pc" azsupport-freetype2:"$A/lib/pkgconfig/freetype2.pc" \
        fontconfig:"$I/libdata/pkgconfig/fontconfig.pc" azsupport-lcms2:"$A/lib/pkgconfig/lcms2.pc" \
        azsupport-libheif:"$A/lib/pkgconfig/libheif.pc"; do
        [ -f "${e#*:}" ] ||
            { echo "== shared: no ${e#*:} of the shared libraries: install the package ${e%%:*} first"; return 1; }
    done
    echo "== shared libraries and programs: configure, gmake and gmake install-strip in $2"
    (
        cd "$2" || exit 1
        PATH="${PATH#"$work/bin:"}"
        PKG_CONFIG=pkgconf
        PKG_CONFIG_LIBDIR="$A/lib/pkgconfig:$I/libdata/pkgconfig:/usr/libdata/pkgconfig"
        CPPFLAGS="-I$A/include"
        LDFLAGS="-L$A/lib -Wl,-rpath,$A/lib -pie -Wl,-z,relro,-z,now"
        export PATH PKG_CONFIG PKG_CONFIG_LIBDIR CPPFLAGS LDFLAGS
        unset PKG_CONFIG_PATH
        # shellcheck disable=SC2046
        ./configure --prefix="$I" --libdir="$A/lib" --includedir="$A/include" LIBS="-lc++ -lpthread -lm" \
            PTHREAD_LIBS=-lpthread $(conf_opts configure) $(conf_opts "configure$v") \
            $(if [ "$v" = 6 ] && [ -n "$s6" ]; then echo "--program-suffix=$s6"; fi) \
            --enable-shared --disable-static --without-modules &&
            gmake -j"$ncpu" && gmake install-strip DESTDIR="$sst"
    ) || { echo "== shared: configure, gmake or gmake install-strip failed ($(df -h "$work" | awk 'NR == 2 { print $4 " free" }'))"; return 1; }
    cp "$2/config.log" "$res/$n-shared-config.log" 2>/dev/null
    l="$sst$A/lib"
    s="$sst$I"
    ls "$l"/libMagickCore-"$v"*.so* "$l"/libMagickWand-"$v"*.so* > /dev/null 2>&1 ||
        { echo "== shared: no libMagickCore-$v or libMagickWand-$v .so in $l: $(ls "$l" 2>/dev/null | tr '\n' ' ')"; return 1; }
    [ -d "$s/bin" ] || { echo "== shared: no programs in $s/bin"; return 1; }
    if [ "$v" = 6 ] && [ -n "$s6" ]; then
        progs="$(cd "$s/bin" && ls | grep -e "$s6\$" | grep -v -e "-config$s6\$" -e "^conjure$s6\$")"
    else
        progs="$(cd "$s/bin" && ls | grep -v -e '-config$' -e '^conjure$')"
    fi
    [ -n "$progs" ] || { echo "== no programs in $s/bin"; return 1; }
    # AZSUPPORT_IM_PART bin or all: the programs
    if [ "$part" != lib ]; then
        keep="$(for p in $progs; do echo "bin/$p"; done)"
        echo "== into $root$I:" $keep
        mkdir -p "$root$I" || return 1
        # shellcheck disable=SC2086
        (cd "$s" && tar -cf - $keep) | (cd "$root$I" && tar -xpf -) || return 1
    fi
    # AZSUPPORT_IM_PART lib or all: the rest
    if [ "$part" != bin ]; then
        keep="$(cd "$s" && ls -d "etc/ImageMagick-$v" "share/ImageMagick-$v" 2>/dev/null)"
        echo "== into $root$I:" $keep
        mkdir -p "$root$I" || return 1
        # shellcheck disable=SC2086
        (cd "$s" && tar -cf - $keep) | (cd "$root$I" && tar -xpf -) || return 1
        cp "$policy" "$root$I/etc/ImageMagick-$v/policy.xml" || return 1
        mkdir -p "$root$A/lib" || return 1
        keep="$(cd "$l" && ls -d libMagickCore-"$v"*.so* libMagickWand-"$v"*.so* ImageMagick-"$v".* 2>/dev/null)"
        echo "== into $root$A/lib:" $keep
        # shellcheck disable=SC2086
        (cd "$l" && tar -cf - $keep) | (cd "$root$A/lib" && tar -xpf -) || return 1
        [ -d "$sst$A/include/ImageMagick-$v" ] || { echo "== shared: no headers in $sst$A/include/ImageMagick-$v"; return 1; }
        # the .pc files: in libdata/pkgconfig of the prefix (USES=pathfix of the port), or in lib/pkgconfig
        pcd=""
        for d in "$sst$I/libdata/pkgconfig" "$l/pkgconfig" "$sst$I/lib/pkgconfig"; do
            if ls "$d"/MagickWand-"$v"*.pc > /dev/null 2>&1; then pcd="$d"; break; fi
        done
        [ -n "$pcd" ] || { echo "== shared: no MagickWand-$v .pc in $sst$I/libdata/pkgconfig, $l/pkgconfig or $sst$I/lib/pkgconfig"; return 1; }
        mkdir -p "$root$A/lib/pkgconfig" "$root$A/include" || return 1
        cp -R "$sst$A/include/ImageMagick-$v" "$root$A/include/" || return 1
        # libdir and includedir are those of $A already (configure was given them);
        # of ImageMagick 6 only those with its version in the name (MagickWand-6.pc):
        # those without it (MagickWand.pc, ImageMagick.pc) are those of ImageMagick 7
        for pc in "$pcd"/*.pc; do
            if [ "$v" = 6 ]; then case "${pc##*/}" in *-6.*) ;; *) continue ;; esac; fi
            cp "$pc" "$root$A/lib/pkgconfig/${pc##*/}" || return 1
        done
        echo "== .pc files into $root$A/lib/pkgconfig: $(cd "$root$A/lib/pkgconfig" && ls | tr '\n' ' ')"
        mc="$(cd "$root$A/lib/pkgconfig" && ls MagickCore-"$v"*.pc 2>/dev/null | head -n 1)"
        mw="$(cd "$root$A/lib/pkgconfig" && ls MagickWand-"$v"*.pc 2>/dev/null | head -n 1)"
        [ -n "$mc" ] && [ -n "$mw" ] ||
            { echo "== shared: no MagickCore-$v or MagickWand-$v .pc: $(ls "$root$A/lib/pkgconfig" | tr '\n' ' ')"; return 1; }
        # the config scripts imagick of PHP runs, of the same names: ImageMagick 7 in
        # $A/bin (imagick7: --with-imagick=$A), ImageMagick 6 in
        # $A/libexec/ImageMagick-6/bin (imagick6: --with-imagick=$A/libexec/ImageMagick-6)
        if [ "$v" = 7 ]; then cb="$A/bin"; else cb="$A/libexec/ImageMagick-6/bin"; fi
        mkdir -p "$root$cb" || return 1
        config_wrap MagickCore-config "${mc%.pc}" "$A" shared "$cb"
        config_wrap MagickWand-config "${mw%.pc}" "$A" shared "$cb"
    fi
    rm -rf "$sst"
    return 0
}

# b_im7_static <name> <source>: ImageMagick 7 static, only for the static imagick of
# PHP built on a server (tools/azsupport-ports.sh of azsupport/php-src): its static libraries,
# headers and .pc files in the static tree $S (the configuration they read stays that
# of /usr/local/etc/ImageMagick-7), with bin/MagickWand-config and
# bin/MagickCore-config there printing the static link line; its programs are not
# kept (those of the package are of b_im_shared).
b_im7_static() {
    n="$1"; src="$2"
    st="$work/stage-$n"
    rm -rf "$st"
    (
        cd "$src" || exit 1
        # shellcheck disable=SC2046
        ./configure --prefix="$I" LIBS="-lc++ -lpthread -lm" \
            PTHREAD_LIBS=-lpthread $(conf_opts configure) $(conf_opts configure7) &&
            gmake -j"$ncpu" && gmake install-strip DESTDIR="$st"
    ) || { echo "== static: configure, gmake or gmake install-strip failed ($(df -h "$work" | awk 'NR == 2 { print $4 " free" }'))"; return 1; }
    echo "== static: installed into $st"
    cp "$src/config.log" "$res/$n-config.log" 2>/dev/null
    s="$st$I"
    mkdir -p "$root$S/lib/pkgconfig" "$root$S/include" "$root$S/bin" || return 1
    # the names of the port (its post-patch strips the Q16HDRI of the names):
    # libMagickCore-7.a, libMagickWand-7.a, MagickCore-7.pc, MagickWand-7.pc
    cp "$s"/lib/libMagick*-7*.a "$root$S/lib/" && cp -R "$s/include/ImageMagick-7" "$root$S/include/" ||
        { echo "== no static libraries or headers of ImageMagick 7 in $s: $(ls "$s/lib" | tr '\n' ' ')"; return 1; }
    # the .pc files: in libdata/pkgconfig, as the port puts them (lib/pkgconfig without it)
    pcd="$s/libdata/pkgconfig"; [ -d "$pcd" ] || pcd="$s/lib/pkgconfig"
    ls "$pcd"/*.pc > /dev/null 2>&1 || { echo "== no .pc files of ImageMagick 7 in $s/libdata/pkgconfig or $s/lib/pkgconfig"; return 1; }
    for pc in "$pcd"/*.pc; do
        sed -e "s|^prefix=$I\$|prefix=$S|" -e "s|=$I/include/|=$S/include/|g" -e "s|=$I/lib\$|=$S/lib|" \
            "$pc" > "$root$S/lib/pkgconfig/${pc##*/}" || return 1
    done
    # the C++ runtime and the threads of libheif and libde265, for a static link line
    for pc in "$root$S"/lib/pkgconfig/MagickCore*.pc "$root$S"/lib/pkgconfig/ImageMagick*.pc; do
        pc_add "$pc" Libs.private -lc++ -lpthread -lm
    done
    mc="$(cd "$root$S/lib/pkgconfig" && ls MagickCore-7*.pc 2>/dev/null | head -n 1)"
    mw="$(cd "$root$S/lib/pkgconfig" && ls MagickWand-7*.pc 2>/dev/null | head -n 1)"
    [ -n "$mc" ] && [ -n "$mw" ] ||
        { echo "== no MagickCore-7 or MagickWand-7 .pc: $(ls "$root$S/lib/pkgconfig" | tr '\n' ' ')"; return 1; }
    config_wrap MagickCore-config "${mc%.pc}" "$S" static
    config_wrap MagickWand-config "${mw%.pc}" "$S" static
    rm -rf "$st"
    return 0
}

# One ImageMagick: after the port's patches those of graphics/ImageMagick<6|7>/files/<name>-*.patch,
# configure with the lines of the conf (configure, configure6 or configure7); the
# package of b_im_shared; ImageMagick 7 also static (b_im7_static) first, from a copy
# of the patched source.
b_im() {
    n="$1"; src="$2"; v="${n#imagemagick}"
    root="$(root_of "$v")"
    rm -rf "$root"
    for p in "$tools/../graphics/ImageMagick$v/files/$n"-*.patch; do
        [ -f "$p" ] || continue
        echo "== graphics/ImageMagick$v/files/${p##*/}"
        patch -p1 -N -s -d "$src" < "$p" || { echo "== ${p##*/} does not apply"; return 1; }
    done
    fix_guess "$src"
    if [ "$v" = 7 ]; then
        # a copy of the patched source for the shared build: each configure starts from
        # the tree of make patch, without fetching and patching it again; in the work
        # directory of the ports, removed with it
        shsrc="$work/wrk/$n-shared"
        rm -rf "$shsrc"
        cp -Rp "$src" "$shsrc" ||
            { echo "== cannot copy $src to $shsrc ($(df -h "$work" | awk 'NR == 2 { print $4 " free" }'))"; return 1; }
        # the static libraries go with the shared ones (AZSUPPORT_IM_PART lib or all)
        if [ "$part" != bin ]; then b_im7_static "$n" "$src" || return 1; fi
        b_im_shared "$n" "$shsrc" 7 || return 1
    else
        b_im_shared "$n" "$src" 6 || return 1
    fi
    [ "$part" != bin ] || return 0
    mkdir -p "$root$I/share/licenses/ImageMagick$v"
    for f in LICENSE NOTICE; do [ -f "$src/$f" ] && cp "$src/$f" "$root$I/share/licenses/ImageMagick$v/$f"; done
    return 0
}

take_args() {
    take_ver=""
    t="$(take_of "$1")"
    [ -n "$t" ] || return 0
    # shellcheck disable=SC2086
    set -- $t "$2"
    take_ver="$1"
    tf="${2%%,*}"; tf="${tf##*/}"
    mkdir -p "$work/distfiles"
    if [ ! -f "$work/distfiles/$tf" ] || [ "$(sha256 -q "$work/distfiles/$tf")" != "$3" ]; then
        rm -f "$work/distfiles/$tf"
        if [ -f "$takedist/$tf" ] && [ "$(sha256 -q "$takedist/$tf")" = "$3" ]; then
            # a distfile of the port (its fetch phase, checked against its distinfo)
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
        echo "== $tf: SHA-256 $(sha256 -q "$work/distfiles/$tf"), not $3 as in imagemagick.conf" >&2
        return 1
    fi
    printf 'TIMESTAMP = %s\nSHA256 (%s) = %s\nSIZE (%s) = %s\n' "$(date +%s)" "$tf" "$3" "$tf" \
        "$(stat -f %z "$work/distfiles/$tf")" > "$work/distinfo-take-$n"
    wd="$(pmake "$5" -V WRKDIR)"
    pd="$tools/../graphics/ImageMagick${n#imagemagick}/files/deps/$n-$take_ver"
    # its own DISTDIR: the ports' one (AZSUPPORT_DISTDIR) may not be writable
    printf '%s\n' "DISTDIR=$work/distfiles" "DISTFILES=$tf" "PATCHFILES=" "DISTINFO_FILE=$work/distinfo-take-$n" "WRKSRC=$wd/$4"
    if [ -d "$pd" ]; then printf '%s\n' "PATCHDIR=$pd"; fi
}

port_patches() {
    fd="$(pmake "$1" -V FILESDIR 2>/dev/null)"
    np="$(ls "$fd" 2>/dev/null | grep -c '^patch-')"
    ne="$(pmake "$1" -V EXTRA_PATCHES 2>/dev/null | wc -w | tr -d ' ')"
    echo $(( np + ne ))
}

# build_one <name>: fetch, check, extract and patch with the ports framework, then b_im
build_one() {
    n="$1"
    port="$(port_of "$n")"
    log="$res/$n.log"
    start=$(date +%s)
    targs="$(take_args "$n" "$port" 2>"$res/$n.take")"
    trc=$?
    take_of "$n" | grep -q . && take_ver="$(take_of "$n" | awk '{ print $1 }')" || take_ver=""
    (
        if [ "$trc" != 0 ]; then cat "$res/$n.take"; echo "== $n: the release of the take line could not be had"; exit 1; fi
        if [ -n "$take_ver" ]; then
            echo "== $n: $port at $ports_commit with the release $take_ver of the take line in imagemagick.conf:"
            # the failed tries before the one that worked
            [ ! -s "$res/$n.take" ] || cat "$res/$n.take"
            printf '   %s\n' $targs
        else
            echo "== $n: $port at $ports_commit"
        fi
        # shellcheck disable=SC2086
        pmake "$port" $targs clean >/dev/null 2>&1
        # shellcheck disable=SC2086
        pmake "$port" $targs patch || { echo "make patch failed"; exit 1; }
        # shellcheck disable=SC2086
        src="$(pmake "$port" $targs -V WRKSRC)"
        echo "== source: $src"
        b_im "$n" "$src" || exit 1
    ) > "$log" 2>&1
    rc=$?
    ver="$(pmake "$port" -V PKGVERSION 2>/dev/null)"
    pkgname="$(pmake "$port" -V PKGNAME 2>/dev/null)"
    if [ -n "$take_ver" ]; then
        epoch="$(pmake "$port" -V PORTEPOCH 2>/dev/null)"
        case "$epoch" in ""|0) epoch="" ;; *) epoch=",$epoch" ;; esac
        pkgname="${pkgname%-*}-$take_ver$epoch"
        ver="$take_ver (port: $ver)"
    fi
    if [ "$rc" = 0 ]; then
        printf '%-13s OK    %-20s %-22s %4ss\n' "$n" "$ver" "$port" "$(( $(date +%s) - start ))" >> "$res/summary.txt"
        printf '%s %s %s\n' "$n" "$pkgname" "$port" >> "$res/built.txt"
    else
        printf '%-13s FAIL  %-20s %-22s %4ss (%s.log)\n' "$n" "$ver" "$port" "$(( $(date +%s) - start ))" "$n" >> "$res/summary.txt"
        {
            tail -n 40 "$log"
            echo "== disk: $(df -h "$work" | awk 'NR == 2 { print $4 " free of " $2 }')"
            echo "== errors in the log:"
            grep -n -E '\*\*\*|Error [0-9]+|No space|[Ee]rror:' "$log" | tail -n 20
        } > "$res/$n.tail"
    fi
    say "$n: $(tail -n 1 "$res/summary.txt" | awk '{ print $2 }')"
    return "$rc"
}

# manifest <im name>: imagemagick-results/<name>.VERSIONS
manifest() {
    im="$1"; v="${im#imagemagick}"
    {
        echo "ImageMagick $v for FreeBSD $major (amd64, $cputype), built $(date '+%Y-%m-%d %H:%M %Z') on $(uname -sr)"
        echo "freebsd-ports $ports_commit; CFLAGS: $CFLAGS"
        echo "libraries: the shared ones of $A/lib (a package azsupport-<name> each, with that run path): libpng, mozjpeg, libwebp, FreeType, expat, lcms2, libheif, libde265, dav1d, SVT-AV1; fontconfig of $I/lib (the package fontconfig)"
        echo
        while read -r n pkgname port; do
            [ "$n" = "$im" ] || continue
            printf '%-13s %-26s %s\n' "$n" "$pkgname" "$port"
            t="$(take_of "$n")"
            if [ -n "$t" ]; then
                # shellcheck disable=SC2086
                set -- $t
                echo "    ${2##*/} sha256 $3 (upstream release $1, ahead of the port: take line of imagemagick.conf)"
            else
                di="$(pmake "$port" -V DISTINFO_FILE 2>/dev/null)"
                for d in $(pmake "$port" -V DISTFILES 2>/dev/null) $(pmake "$port" -V PATCHFILES 2>/dev/null); do
                    d="${d%%:*}"
                    awk -v d="$d" '$1 == "SHA256" { f = $2; gsub(/[()]/, "", f); b = f; sub(/.*\//, "", b)
                        if (b == d) print "    " f " sha256 " $4 }' "$di"
                done
            fi
            np="$(port_patches "$port")"
            [ "$np" -gt 0 ] && echo "    $np patches of the port"
            for p in "$tools/../graphics/ImageMagick$v/files/$n"-*.patch; do
                [ -f "$p" ] && echo "    graphics/ImageMagick$v/files/${p##*/}: $(head -n 1 "$p")"
            done
        done < "$res/built.txt"
        echo
        echo "configure (after --prefix=$I and the flags):"
        { conf_opts configure; conf_opts "configure$v"; } | sed 's/^/    /'
        echo
        if [ "$v" = 6 ]; then
            echo "Programs: $I/bin/*$s6 (convert$s6, identify$s6, mogrify$s6, composite$s6, ...), linking the shared libraries"
            echo "$(sonames "$(root_of 6)$A/lib" 6 | tr "\n" " " | sed "s/ *$//") in $A/lib (the options above with --enable-shared"
            echo "--disable-static, against the shared libraries of $A, run path $A/lib)."
        else
            echo "Programs: $I/bin/magick and the names linked to it (convert, identify, mogrify, composite, ...),"
            echo "linking the shared libraries $(sonames "$(root_of 7)$A/lib" 7 | tr "\n" " " | sed "s/ *$//") in $A/lib (the options above"
            echo "with --enable-shared --disable-static, against the shared libraries of $A, run path $A/lib), which"
            echo "imagick of the PHP packages (pkg mode) links too: $A/include/ImageMagick-7,"
            echo "$A/lib/pkgconfig/MagickWand-7.pc, $A/bin/MagickWand-config. For the static imagick of PHP built on a"
            echo "server: $S/lib/libMagickCore-7.a, libMagickWand-7.a, $S/include/ImageMagick-7, $S/bin/MagickWand-config"
            echo "(the static link line), built with the options above (static)."
        fi
        echo "Policy: $I/etc/ImageMagick-$v/policy.xml (graphics/ImageMagick7/files/policy.xml)."
        echo "Licences: $I/share/licenses/ImageMagick$v/. Sources: the distfiles above (their SHA-256), the patches of the"
        echo "port at the commit above and tools/imagemagick-build.sh of https://github.com/azsupport/ports"
        echo "(graphics/ImageMagick7/files/imagemagick.conf)."
    } > "$res/$im.VERSIONS"
}

# sonames <dir> <6|7>: the SONAME of each shared library of that ImageMagick in <dir>
sonames() {
    for f in "$1"/libMagickCore-"$2"*.so* "$1"/libMagickWand-"$2"*.so*; do
        [ -f "$f" ] && [ ! -L "$f" ] || continue
        readelf -d "$f" | sed -n 's/.*[Ll]ibrary soname: \[\(.*\)\].*/\1/p'
    done
}

# check_shared <6|7>: the shared libraries of that ImageMagick: a SONAME, the run path
# $A/lib (RUNPATH, or RPATH), RELRO and BIND_NOW, only libraries of $A/lib and of the
# base system (ldd, with those of the stage first); the line imagemagick<6|7>-so of
# summary.txt, the details in shared.txt.
check_shared() {
    v="$1"
    l="$(root_of "$v")$A/lib"
    bad=""; names=""
    for f in "$l"/libMagickCore-"$v"*.so* "$l"/libMagickWand-"$v"*.so*; do
        [ -f "$f" ] && [ ! -L "$f" ] || continue
        b="${f##*/}"
        so="$(readelf -d "$f" | sed -n 's/.*[Ll]ibrary soname: \[\(.*\)\].*/\1/p')"
        rp="$(readelf -d "$f" | sed -n 's/.*[Ll]ibrary r\(un\)\{0,1\}path: \[\(.*\)\].*/\2/p')"
        relro="$(readelf -l "$f" | grep -c GNU_RELRO)"
        now="$(readelf -d "$f" | grep -c -E 'BIND_NOW|FLAGS_1.*NOW')"
        libs="$(LD_LIBRARY_PATH="$l" ldd "$f" | awk 'NR > 1 { print ($3 == "not" ? $1 "(not-found)" : $3) }' | tr '\n' ' ' | sed 's/ *$//')"
        printf '%s: SONAME %s, run path %s, RELRO %s, BIND_NOW %s; libraries: %s\n' \
            "$b" "${so:-none}" "${rp:-none}" "$relro" "$now" "$libs" >> "$res/shared.txt"
        names="$names ${so:-?}"
        [ -n "$so" ] || bad="$bad $b: no SONAME;"
        # libtool may name the directory twice (its own -rpath for the library it links
        # with, and LDFLAGS): every part of the run path has to be $A/lib
        case ":$rp:" in *":$A/lib:"*) ;; *) bad="$bad $b: run path ${rp:-none}, not $A/lib;" ;; esac
        other="$(printf '%s\n' "$rp" | tr ':' '\n' | grep -v -x -F "$A/lib" | tr '\n' ' ')"
        [ -z "$other" ] || bad="$bad $b: run path $rp has more than $A/lib;"
        [ "$relro" -gt 0 ] || bad="$bad $b: no RELRO;"
        [ "$now" -gt 0 ] || bad="$bad $b: no BIND_NOW;"
        for p in $libs; do
            case "$p" in
                "$A"/lib/*|"$l"/*|/lib/*|/usr/lib/*|"$I"/lib/libfontconfig.so.*) ;;
                *) bad="$bad $b: links $p, not of $A/lib, fontconfig of $I/lib or the base system;" ;;
            esac
        done
    done
    [ -n "$names" ] || bad=" no libMagickCore-$v or libMagickWand-$v .so in $l;"
    if [ -z "$bad" ]; then
        printf '%-13s OK    sonames:%s; run path %s\n' "imagemagick$v-so" "$names" "$A/lib" >> "$res/summary.txt"
    else
        printf '%-13s FAIL  sonames:%s;%s (shared.txt)\n' "imagemagick$v-so" "${names:- none}" "$bad" >> "$res/summary.txt"
        echo "imagemagick$v shared libraries:$bad" >> "$res/bins-bad.txt"
    fi
}

# The programs: PIE, RELRO, BIND_NOW, the run path $A/lib, libraries of $A/lib (their
# own in the stage, those of azsupport), libfontconfig of $I/lib and of the base system only.
check_bins() {
    im="$1"; r="$(root_of "${im#imagemagick}")$I"; sl="$(root_of "${im#imagemagick}")$A/lib"
    case "$im" in imagemagick6) progs="convert$s6 identify$s6 mogrify$s6 composite$s6" ;; *) progs="magick" ;; esac
    for b in $progs; do
        f="$r/bin/$b"
        [ -x "$f" ] || { echo "$im $b: missing" >> "$res/bins-bad.txt"; continue; }
        type="$(readelf -h "$f" | awk '/Type:/ { print $2 }')"
        relro="$(readelf -l "$f" | grep -c GNU_RELRO)"
        now="$(readelf -d "$f" | grep -c -E 'BIND_NOW|FLAGS_1.*NOW')"
        libs="$(LD_LIBRARY_PATH="$sl" ldd "$f" | awk 'NR > 1 { print ($3 == "not" ? $1 "(not-found)" : $3) }' | tr '\n' ' ' | sed 's/ *$//')"
        rp="$(readelf -d "$f" | sed -n 's/.*[Ll]ibrary r[a-z]*path: \[\(.*\)\].*/\1/p')"
        printf '%s %s: %s KB, ELF type %s, RELRO %s, BIND_NOW %s, run path %s; libraries: %s\n' "$im" "$b" \
            "$(du -Ak "$f" | cut -f1)" "$type" "$relro" "$now" "${rp:-none}" "$libs" >> "$res/bins.txt"
        case ":$rp:" in *":$A/lib:"*) ;; *) echo "$im $b: run path ${rp:-none}, not $A/lib" >> "$res/bins-bad.txt" ;; esac
        for l in $libs; do
            case "$l" in
                /lib/* | /usr/lib/* | "$sl"/* | "$A"/lib/* | "$I"/lib/libfontconfig.so.*) ;;
                *) echo "$im $b: links $l, not of $A/lib, fontconfig of $I/lib or the base system" ;;
            esac
        done >> "$res/bins-bad.txt"
        [ "$type" = DYN ] || echo "$im $b: not a PIE (ELF type $type)" >> "$res/bins-bad.txt"
        [ "$relro" -gt 0 ] || echo "$im $b: no RELRO" >> "$res/bins-bad.txt"
        [ "$now" -gt 0 ] || echo "$im $b: no BIND_NOW" >> "$res/bins-bad.txt"
    done
    case "$im" in imagemagick6) LD_LIBRARY_PATH="$sl" "$r/bin/convert$s6" -version ;; *) LD_LIBRARY_PATH="$sl" "$r/bin/magick" -version ;; esac > "$res/$im-version.txt" 2>&1
}

mkdir -p "$res" "$work"
fetch_only=""
if [ "${1:-}" = "--fetch" ]; then fetch_only=1; shift; fi
ims="${1:-$ims_all}"
[ $# -le 1 ] || { echo "usage: sh tools/imagemagick-build.sh [--tools | --fetch] [<name>]" >&2; exit 2; }
for im in $ims; do
    [ -n "$(port_of "$im")" ] || { echo "imagemagick-build: $im is not an im line of $conf" >&2; exit 2; }
done
# --fetch: the distfiles of the official port, by its own make fetch into AZSUPPORT_DISTDIR
# (the post-fetch of our port), so that the build needs no network; not for one
# with a take line (its release file is a distfile of our port)
if [ -n "$fetch_only" ]; then
    ports_check || exit 1
    rc=0
    for im in $ims; do
        if [ -n "$(take_of "$im")" ]; then echo "imagemagick-build: $im: the release of its take line is a distfile of the port"; continue; fi
        say "fetch $im ($(port_of "$im"))"
        pmake "$(port_of "$im")" fetch || { echo "imagemagick-build: $im: make fetch of $(port_of "$im") failed" >&2; rc=1; }
    done
    exit "$rc"
fi
report() {
    echo "== $res/summary.txt"
    cat "$res/summary.txt" "$res/bins.txt" "$res/shared.txt" 2>/dev/null
    for f in "$res"/*.tail "$res/bins-bad.txt"; do
        [ -s "$f" ] || continue
        echo "== $f"
        cat "$f"
    done
}
rm -f "$res"/*.tail "$res/bins-bad.txt" "$res/bins.txt"
: > "$res/summary.txt"; : > "$res/built.txt"
cpu_model="$(sysctl -n hw.model 2>/dev/null)"
printf 'flags:    %s\ncpu:      %s\n' "$CFLAGS" "${cpu_model:-?}" >> "$res/summary.txt"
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
    printf '%-13s FAIL  this CPU (%s) %s -march=%s: code built for it cannot run here\n' \
        cpu "${cpu_model:-?}" "${why:-cannot tell the features of}" "$cputype" >> "$res/summary.txt"
    echo "imagemagick-build: this CPU ${why:-cannot tell the features of} -march=$cputype" >&2
    exit 1
fi
# the static tree (the package azsupport) only for the static build of ImageMagick 7
# (AZSUPPORT_IM_PART lib or all: graphics/libimagemagick7); the shared libraries: b_im_shared
need_static=""
case " $ims " in *" imagemagick7 "*) [ "$part" = bin ] || need_static=1 ;; esac
for pc in ${need_static:+libpng16 libjpeg libwebp freetype2 fontconfig lcms2 libheif}; do
    if [ ! -f "$S/lib/pkgconfig/$pc.pc" ]; then
        printf '%-13s FAIL  no %s of the static libraries in %s/lib/pkgconfig: install the package azsupport first (azsupport/azsupport)\n' libs "$pc" "$S" >> "$res/summary.txt"
        echo "imagemagick-build: no $S/lib/pkgconfig/$pc.pc; install the package azsupport first (the port azsupport/azsupport)" >&2
        exit 1
    fi
done
ports_check || { echo "ports         FAIL  $ports is not freebsd-ports $ports_commit of deps.conf" >> "$res/summary.txt"; report; exit 1; }
rc=0
for im in $ims; do
    say "$im ($(port_of "$im"))"
    if build_one "$im"; then
        manifest "$im"
        : > "$res/shared.txt"
        # the programs of AZSUPPORT_IM_PART bin (they run with the libraries of the package
        # libimagemagick<6|7> the port builds with) or all, the libraries of lib or all
        [ "$part" = lib ] || check_bins "$im"
        [ "$part" = bin ] || check_shared "${im#imagemagick}"
        if ! grep -q "^$im " "$res/bins-bad.txt" 2>/dev/null; then
            v="${im#imagemagick}"
            # VERSIONS with the libraries: one package of the two has it
            [ "$part" = bin ] || { mkdir -p "$(root_of "$v")$I/share/doc/ImageMagick$v" &&
                cp "$res/$im.VERSIONS" "$(root_of "$v")$I/share/doc/ImageMagick$v/VERSIONS"; } || rc=1
            echo "installed: $im into the stage $(root_of "$v") ($(du -Ask "$(root_of "$v")" | cut -f1) KB)" >> "$res/summary.txt"
        else
            rc=1
        fi
        # its work directory, for the space of the next one
        rm -rf "$work/wrk"
    else
        rc=1
    fi
done
rm -rf "$work/wrk"
report
exit "$rc"
