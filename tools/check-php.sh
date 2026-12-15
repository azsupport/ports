#!/bin/sh
# check-php.sh - check the PHP packages of one version installed on this machine
# (the FreeBSD VM of tools/build.sh, as root, after pkg add of the packages): the
# core phpXY, apache24-phpXY and the phpXY-<module> packages, with the checks of
# php-src tools/build-pkg.sh:
#   - php -v of the core, php -m with the ini files of the modules (no warning);
#   - per installed phpXY-<module> package: its ini in etc/phpXY/conf.d
#     (ext-<NN>-<module>.ini, from the @sample of the package: opcache 10 with
#     zend_extension, session 18, the others 20 or 30, the ionCube Loader
#     (devel/phpXY-ioncube) 05 with zend_extension=ioncube_loader.so, before
#     opcache; the line of openswoole off) and the module in php -m
#     (the loader as the Zend module "the ionCube PHP Loader"; gmagick next to
#     imagick, and in its CLI profile too:
#     php74-profile gmagick -m lists gmagick and not imagick; openswoole loaded on
#     its own, with the modules of
#     conf.d but swoole: they define the same classes);
#   - per installed phpXY-<module> package, its module loaded with php -n and
#     only the modules of the packages it depends on (pkg query %dn, directly
#     or not, each after those it needs; opcache as zend_extension), under
#     LD_BIND_NOW=1 with the same files in LD_PRELOAD: a function that none of
#     the loaded files defines then fails the load (mysqlnd.so as phpize linked
#     it, without libcrypto and libz), not its first call in a request.
#     LD_PRELOAD for the rtld of FreeBSD: it binds at once only the files it
#     loads at the start, not those of dlopen (PHP's, with RTLD_LAZY), whatever
#     LD_BIND_NOW says (glibc applies it to dlopen too); PHP's dlopen then
#     finds the module loaded;
#   - intl (phpXY-intl), with php -n and only intl and the modules it depends
#     on, a line each: Normalizer::normalize (the NFC of a decomposed letter),
#     NumberFormatter, IntlDateFormatter (a fixed time, a pattern and UTC) and
#     Collator (a German list) of de_DE, each against the exact string of ICU
#     76 (the ICU of azbsd); the time zone data: the version of
#     IntlTimeZone::getTZDataVersion() that of the ICU patch of azbsd
#     (azbsd/azbsd/files/deps/icu-*.patch, its TZVersion) and America/Asuncion on
#     -03:00 in July 2026 (tz 2025a and later); locale_filter_matches() of a tag
#     whose extensions ICU 70 and later canonicalize to keywords (5.6:
#     devel/php56-intl/files/patch-icu70); MessageFormatter with 12 arguments
#     (bug #74484);
#   - ssh2 (phpXY-ssh2): ssh2_connect() to the sshd of this machine, the key
#     exchange (libssh2 of azbsd); SFTP against an sshd of the check (/usr/sbin/sshd
#     on 127.0.0.1, a port, keys and a config of its own in the temporary
#     directory: root by its key only; stopped at the end): a file written and
#     one read through ssh2.sftp:// with the SFTP resource in the URL (5.6, ssh2
#     0.13: "ssh2.sftp://$sftp/...", its "Resource id #N", which
#     security/php56-ssh2/files/patch-ssh2-0.13 parses (freebsd/pecl/ of the fork
#     until 07.12.2026); 7.4 and later the number,
#     intval($sftp)) and ssh2_sftp_stat(); curl (phpXY-curl): SCP and SFTP among
#     the protocols of curl_version() (libcurl.so.4 of the package curl, with
#     libssh2 of azbsd);
#   - gd (phpXY-gd): the libgd of azbsd, imageantialias(), no XPM, a PNG; imagerotate()
#     of a palette image by 0, 180 and, with IMG_NEAREST_NEIGHBOUR, 45 degrees
#     (libgd #810 and #929, azbsd/azbsd/files/deps/gd-2.3.3.patch): truecolor images
#     of the right sizes and pixels (by 45 degrees the frame of the libgd: 36x36 with
#     libgd 2.3, 37x36 with 2.4), the image of the caller still there;
#   - xsl (phpXY-xsl): a stylesheet with result tree fragments in variables,
#     exsl:node-set() of them, a fragment per call of a template and key() on a
#     fragment, 50 transformations in a row (libxslt of azbsd, whose fragments are
#     in lists of their own since CVE-2025-10911);
#   - openssl (phpXY-openssl): https:// from a server of the same php on
#     127.0.0.1 that answers and closes without close_notify (a TCP shutdown):
#     the body and no warning (OpenSSL 3 calls that "unexpected eof while
#     reading": SSL_OP_IGNORE_UNEXPECTED_EOF, bug #79589; 5.6 and 7.4 by
#     backport-openssl3-unexpected-eof.patch of the fork);
#   - the modules with a variant with OpenSSL, the same way: OpenSSL in
#     phpXY-<module>-openssl, none in phpXY-<module> (swoole 6.2 of 8.2 and later:
#     in phpXY-swoole, the only one: it has no build without it): ftp by
#     ftp_ssl_connect(), mysqlnd by its login sha256_password (its extended SSL)
#     among the plugins of phpinfo(), swoole and openswoole by SWOOLE_SSL;
#   - readelf -d of every module of lib/php/<API> and of php, php-cgi, php-fpm and
#     libphp of apache24-phpXY: the libraries they name (NEEDED) in /lib or /usr/lib, or
#     in /usr/local/lib of a package the package of the file depends on, directly or in
#     turn (the libraries of azbsd, their library ports under the official names of their
#     packages since 14.12.2026: libxml2, icu, libiconv...; libpcre2-8 of devel/pcre2 for
#     the core and apache24-phpXY, libcurl.so.4 of ftp/curl for curl, libssl and libcrypto
#     of security/openssl), by the hints of ldconfig; the run path (RUNPATH) none or
#     /usr/local/lib (libtool names it for a library linked there: the OpenSSL of
#     openssl.so, ftp.so, mysqlnd.so and swoole.so), never one of /usr/local/azbsd, the
#     shared tree of the libraries until 14.12.2026;
#   - the compiler of the same files (Mk/Uses/azgcc.mk), by the annotation azbsd_cc
#     of the package of each, its section .comment (the compilers of its objects)
#     and its NEEDED: php, php-cgi, php-fpm and libphp of apache24-phpXY GCC <N> (azbsd_cc
#     gcc<N>; N is AZBSD_GCC of Mk/Uses/azgcc.mk), a module that of its azbsd_cc; GCC:
#     "GCC: (...) <N>." in .comment and no libgcc_s.so.1 (-static-libgcc); clang
#     (intl, swoole, openswoole, imagick, gmagick): no GCC in .comment (which the
#     strip of the base system removes) and no libstdc++ of GCC (C++ with the
#     libc++ of the base system); ioncube_loader.so of phpXY-ioncube is the binary
#     of ionCube, built on FreeBSD 11 (no azbsd_cc): the compiler its .comment names
#     in an OK line, no check;
#   - php-fpm -t with the configs of the package (php-fpm.conf, php-fpm.d/www.conf);
#   - Apache with apache24-phpXY: apachectl -t with its sample as
#     modules.d/280_mod_phpXY.conf (removed again), the module among those Apache
#     loads;
#   - a note (no check) with the time of Zend/bench.php without OPcache (php -n),
#     the script taken from the release tarball of the version in distfiles/php
#     of this tree (or DISTDIR/php).
#
# Usage: sh tools/check-php.sh <version>            (sh tools/check-php.sh 7.4)
#
# Every check prints one line: OK, FAIL with the reason, or SKIP with the reason;
# the same lines go to results/check-php-<version>.txt (RESULTS=<dir> for another
# directory; CHECK_TAG=<tag>: check-php-<version>-<tag>.txt and no time of
# Zend/bench.php, as for the variants with OpenSSL that tools/install-php.sh
# --openssl installs: CHECK_TAG=openssl). PREFIX (/usr/local), AZBSD_GCC (the version of
# GCC, else that of Mk/Uses/azgcc.mk) and DISTDIR (distfiles/ of this tree) can be set.
# Exit status: 0 no check failed, 1 a check failed, 2 usage.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u

usage() { echo "usage: sh tools/check-php.sh <version>  (7.4, 8.4, ...)" >&2; exit 2; }
[ $# -eq 1 ] || usage
ver="$1"
case "$ver" in [0-9].[0-9]) ;; *) usage ;; esac
short="$(echo "$ver" | tr -d .)"
P="${PREFIX:-/usr/local}"
etc="$P/etc/php$short"
php="$P/bin/php$short"
fpm="$P/sbin/php$short-fpm"
modso="$P/libexec/apache24/libphp$short.so"
modsample="$P/etc/apache24/modules.d/280_mod_php$short.conf.sample"
case "$ver" in 5.*) apmod=php5_module ;; 7.*) apmod=php7_module ;; *) apmod=php_module ;; esac
libdirs="/lib /usr/lib"
# this tree: the version of GCC of the PHP ports (AZBSD_GCC of Mk/Uses/azgcc.mk), the
# release tarballs of PHP (distfiles/php, as tools/build.sh fetches them)
top="$(cd "$(dirname "$0")/.." 2>/dev/null && pwd)"
gccv="${AZBSD_GCC:-$(sed -n 's/^AZBSD_GCC?=[[:space:]]*\([0-9][0-9]*\).*$/\1/p' "$top/Mk/Uses/azgcc.mk" 2>/dev/null | head -n 1)}"
distphp="${DISTDIR:-$top/distfiles}/php"

res="${RESULTS:-results}"
mkdir -p "$res" || { echo "check-php: cannot make the directory $res" >&2; exit 2; }
sum="$res/check-php-$ver${CHECK_TAG:+-$CHECK_TAG}.txt"
: > "$sum" || { echo "check-php: cannot write $sum" >&2; exit 2; }
tmp="$(mktemp -d "${TMPDIR:-/tmp}/check-php.XXXXXX")" || { echo "check-php: no temporary directory" >&2; exit 2; }
apconf=""
sshd_pidf="$tmp/sshd/sshd.pid"; tls_pid=""
cleanup() {
    [ -n "$apconf" ] && rm -f "$apconf"
    [ -s "$sshd_pidf" ] && kill "$(cat "$sshd_pidf")" 2> /dev/null
    [ -n "$tls_pid" ] && kill "$tls_pid" 2> /dev/null
    rm -rf "$tmp"
}
trap cleanup EXIT
trap 'exit 1' INT TERM

nok=0; nfail=0; nskip=0
say() { printf '%s\n' "$*"; printf '%s\n' "$*" >> "$sum"; }
ok() { say "OK   $1${2:+: $2}"; nok=$((nok + 1)); }
fail() { say "FAIL $1: $2"; nfail=$((nfail + 1)); }
skip() { say "SKIP $1: $2"; nskip=$((nskip + 1)); }
first() { printf '%s\n' "$1" | sed -n '/[^[:space:]]/{p;q;}'; }
last3() { printf '%s\n' "$1" | sed '/^[[:space:]]*$/d' | tail -n 3 | tr '\n' ' ' | sed 's/ *$//'; }

say "check-php $ver${CHECK_TAG:+ ($CHECK_TAG)}: $(uname -sr), $(date '+%d.%m.%Y %H:%M:%S')"
[ "$(id -u)" = 0 ] || say "note: not root; the Apache check needs root (it copies the sample into modules.d)"

# runs <name> <program> [arguments]: the program runs and exits 0; its first line
runs() {
    _n="$1"; shift
    if [ ! -x "$1" ]; then fail "$_n" "no $1"; return 1; fi
    if _o="$("$@" 2>&1 < /dev/null)"; then
        ok "$_n" "$(first "$_o")"
    else
        fail "$_n" "exit $?: $(last3 "$_o")"; return 1
    fi
}

# elf_libs <file>: the libraries readelf -d names (the value texts "Shared library:
# [...]", which the readelf of the base system and that of binutils both print)
# are each in one of $libdirs, or in $P/lib when the package that has it there is
# a dependency of the package of the file, directly or in turn (dep_lib); the run path
# (RUNPATH or RPATH) is none or $P/lib (no directory of /usr/local/azbsd)
# dep_lib <library> <file>: $P/lib/<library> belongs to a package that the package
# of <file> depends on, directly or in turn (a module that links libxml2 through
# libxslt: php85-xsl); its variables are its own (dl_*: elf_libs, which calls it, keeps
# the output of readelf in _d)
dep_lib() {
    dl_o="$(pkg which -q "$P/lib/$1" 2>/dev/null)"; [ -n "$dl_o" ] || return 1
    dl_p="$(pkg which -q "$2" 2>/dev/null)"; [ -n "$dl_p" ] || return 1
    dl_seen=" "; dl_todo="$dl_p"
    while [ -n "$dl_todo" ]; do
        # shellcheck disable=SC2086
        set -- $dl_todo; dl_x="$1"; shift; dl_todo="$*"
        for dl_d in $(pkg query '%dn' "$dl_x" 2> /dev/null); do
            [ "$dl_d" = "${dl_o%-*}" ] && return 0
            case "$dl_seen" in *" $dl_d "*) ;; *) dl_seen="$dl_seen$dl_d "; dl_todo="$dl_todo $dl_d" ;; esac
        done
    done
    return 1
}
elf_libs() {
    _f="$1"; _n="libraries of ${1#"$P"/}"
    [ -f "$_f" ] || { fail "$_n" "no $_f"; return; }
    if ! _d="$(readelf -d "$_f" 2>&1)"; then fail "$_n" "readelf -d: $(last3 "$_d")"; return; fi
    _bad=""; _libs=""
    for _l in $(printf '%s\n' "$_d" | sed -n 's/.*[Ss]hared library: \[\(.*\)\].*/\1/p'); do
        _w=""
        for _dir in $libdirs; do
            if [ -e "$_dir/$_l" ]; then _w="$_dir"; break; fi
        done
        if [ -z "$_w" ] && [ -e "$P/lib/$_l" ] && dep_lib "$_l" "$_f"; then
            _libs="$_libs $_l ($P/lib, of $(pkg which -q "$P/lib/$_l"))"
            continue
        fi
        if [ -z "$_w" ]; then
            _where="found nowhere"
            [ -e "$P/lib/$_l" ] && _where="it is in $P/lib"
            _bad="$_bad $_l is not in $(echo $libdirs | sed 's/ /, /g') ($_where);"
            continue
        fi
        _libs="$_libs $_l"
    done
    # each directory once: libtool may name a directory twice (curl.so of before 14.12.2026:
    # /usr/local/azbsd/lib:/usr/local/azbsd/lib), the same path
    _rp="$(printf '%s\n' "$_d" | sed -n 's/.*[Ll]ibrary r[a-z]*path: \[\(.*\)\].*/\1/p' | tr ':' '\n' |
        awk 'NF && !s[$0]++ { printf "%s%s", (n++ ? ":" : ""), $0 }')"
    if [ -n "$_rp" ] && [ "$_rp" != "$P/lib" ]; then
        _bad="$_bad the run path is $_rp (none but $P/lib);"
    fi
    if [ -n "$_bad" ]; then
        fail "$_n" "$(printf '%s' "${_bad# }" | sed 's/;$//')"
    else
        ok "$_n" "${_libs# }${_rp:+ (run path $_rp)}"
    fi
}

# cc_check <file> [gcc]: the compiler of a file against the annotation azbsd_cc of
# its package (Mk/Uses/azgcc.mk: gcc<N>, or clang<N> of devel/llvm<N> (clang: of the
# packages built before 26.11.2026, by the clang of the base system); "gcc": the file
# must be of GCC).
# gcc<N> (N: $gccv, AZBSD_GCC of Mk/Uses/azgcc.mk): the strings "GCC: (...) <N>.<...>"
# in its section .comment (each object leaves its compiler there; the start files
# of the base system name clang too) and no NEEDED libgcc_s.so.1 (-static-libgcc);
# clang<N> and clang: no GCC in .comment (which the strip of the base system removes),
# a clang of version N there if it is left (clang<N>), and no NEEDED libstdc++ (its C++
# with the libc++ of the base system)
cc_check() {
    _f="$1"; _n="compiler of ${1#"$P"/}"
    [ -f "$_f" ] || { fail "$_n" "no $_f"; return; }
    _p="$(pkg which -q "$_f" 2>/dev/null)"
    [ -n "$_p" ] || { fail "$_n" "no package has $_f"; return; }
    _a="$(pkg query '%At %Av' "$_p" 2>/dev/null | awk '$1 == "azbsd_cc" { print $2; exit }')"
    _c="$(readelf -p .comment "$_f" 2>/dev/null | sed -n 's/^ *\[ *[0-9a-fA-F]*\] *//p' | sort -u)"
    _d="$(readelf -d "$_f" 2>/dev/null | sed -n 's/.*[Ss]hared library: \[\(.*\)\].*/\1/p')"
    _g="$(printf '%s\n' "$_c" | sed -n 's/^GCC: (.*) \([0-9][0-9.]*\).*$/\1/p' | sort -u | tr '\n' ' ' | sed 's/ *$//')"
    _l="$(printf '%s\n' "$_c" | sed -n 's/^.*clang version \([0-9][0-9.]*\).*$/\1/p' | sort -u | tr '\n' ' ' | sed 's/ *$//')"
    _why=""
    # what the file must be: the azbsd_cc of its package, GCC of Mk/Uses/azgcc.mk for "gcc"
    _w="$_a"
    case "$_a" in
        gcc[0-9]*|clang|clang[0-9]*) ;;
        '') _why=" $_p has no annotation azbsd_cc (Mk/Uses/azgcc.mk);" ;;
        *) _why=" $_p has azbsd_cc $_a, neither gcc<N> nor clang<N>;" ;;
    esac
    case "${2:-}:$_a" in
        gcc:gcc[0-9]*) ;;
        gcc:*) _w="gcc$gccv"; [ -n "$_a" ] && _why="$_why $_p has azbsd_cc $_a, not GCC;" ;;
    esac
    case "$_w" in
        gcc*)
            if [ -n "$gccv" ] && [ "$_w" != "gcc$gccv" ]; then
                _why="$_why $_p has azbsd_cc $_w, not gcc$gccv (Mk/Uses/azgcc.mk);"
            fi
            if [ -z "$_c" ]; then
                _why="$_why no section .comment (a strip that removes it: not the strip of the binutils of the ports, STRIPBIN);"
            elif [ -z "$_g" ]; then
                _why="$_why .comment names no GCC: $(printf '%s\n' "$_c" | head -n 2 | tr '\n' ';' | cut -c1-160);"
            else
                for _v in $_g; do
                    case "$_v" in "${_w#gcc}".*) ;; *) _why="$_why .comment names GCC $_v, not ${_w#gcc}.x;" ;; esac
                done
            fi
            if printf '%s\n' "$_d" | grep -qx 'libgcc_s\.so\.1'; then
                _why="$_why NEEDED libgcc_s.so.1 (not linked with -static-libgcc);"
            fi
            _got="GCC $_g, no libgcc_s.so.1" ;;
        clang|clang[0-9]*)
            [ -z "$_g" ] || _why="$_why .comment names GCC $_g;"
            if [ "$_w" != clang ]; then
                for _v in $_l; do
                    case "$_v" in "${_w#clang}".*) ;; *) _why="$_why .comment names clang $_v, not ${_w#clang}.x;" ;; esac
                done
            fi
            _s="$(printf '%s\n' "$_d" | grep '^libstdc++' | head -n 1)"
            [ -z "$_s" ] || _why="$_why NEEDED $_s, the C++ library of GCC;"
            _got="clang ${_l:-(no .comment: the strip of the base system removes it)}"
            if printf '%s\n' "$_d" | grep -qx 'libc++\.so\.1'; then _got="$_got, C++ with libc++.so.1"; fi ;;
    esac
    if [ -n "$_why" ]; then
        fail "$_n" "$(printf '%s' "${_why# }" | sed 's/;$//')"
    else
        ok "$_n" "$_got ($_p: azbsd_cc $_a)"
    fi
}

# has_module <file of php -m> <module>: the module in it (any case)
has_module() { grep -qix "$2" "$1"; }

# mod_of <package>: the module of a phpXY-<module> package, by the name of its
# ini (ext-<NN>-<module>.ini.sample in etc/phpXY/conf.d)
mod_of() {
    pkg query '%Fp' "$1" 2>/dev/null |
        sed -n "s#^$etc/conf.d/ext-[0-9][0-9]-\([^/]*\)\.ini\.sample\$#\1#p" | head -n 1
}

# dep_order <package> [<the packages on the way to it>]: the module packages
# (those of $tmp/pkgs) it depends on (pkg query %dn), directly or through
# another, each after those it depends on, and last itself; one that two of them
# depend on comes twice (the caller keeps the first). A subshell: each call has
# its own variables.
dep_order() (
    for _d in $(pkg query '%dn' "$1" 2>/dev/null | sort); do
        grep -qx "$_d" "$tmp/pkgs" || continue
        case " $* " in *" $_d "*) continue ;; esac
        dep_order "$_d" "$@"
    done
    printf '%s\n' "$1"
)

# intl_check <name> <PHP code> [<arguments of php>]: the code with php -n, the
# extension directory and the arguments (-d lines of intl and the modules it
# depends on); the code prints one line, "OK <what it got>" or "FAIL <what it
# got, what it should be>"; any other output (a warning, an error) fails with
# its first line that is not that of OK
intl_check() {
    _n="$1"; _c="$2"; shift 2
    _o="$("$php" -n -d "extension_dir=$extdir" -d date.timezone=UTC "$@" -r "$_c" 2>&1 < /dev/null)"
    case "$_o" in
        *"
"*) ;;
        "OK "*) ok "$_n" "${_o#OK }"; return ;;
        "FAIL "*) fail "$_n" "${_o#FAIL }"; return ;;
    esac
    fail "$_n" "$(printf '%s\n' "$_o" | sed -n '/^OK /d; /[^[:space:]]/{p;q;}')"
}

# intl_checks [<arguments of php>]: intl on the data of its ICU, each against
# the exact string of ICU 76: the NFC of a decomposed letter, a number, a date
# and an order of de_DE
intl_checks() {
    intl_check "intl: Normalizer::normalize" '
        $s = Normalizer::normalize("Cafe\xCC\x81", Normalizer::FORM_C);
        $h = is_string($s) ? bin2hex($s) : var_export($s, true);
        echo $h === "436166c3a9" ? "OK \"Cafe\" U+0301 -> \"$s\" (NFC, 436166c3a9), ICU " . INTL_ICU_VERSION
            : "FAIL \"Cafe\" U+0301 -> $h, not 436166c3a9";' "$@"
    intl_check "intl: NumberFormatter de_DE" '
        $f = new NumberFormatter("de_DE", NumberFormatter::DECIMAL);
        $s = $f->format(1234567.891);
        $w = "1.234.567,891";
        echo $s === $w ? "OK 1234567.891 -> \"$s\"" : "FAIL 1234567.891 -> " . var_export($s, true) . ", not \"$w\"";' "$@"
    intl_check "intl: IntlDateFormatter de_DE" '
        $p = "EEEE, d. MMMM yyyy, HH:mm:ss";
        $f = new IntlDateFormatter("de_DE", IntlDateFormatter::NONE, IntlDateFormatter::NONE, "UTC",
            IntlDateFormatter::GREGORIAN, $p);
        $s = $f->format(1234567890);
        $w = "Freitag, 13. Februar 2009, 23:31:30";
        echo $s === $w ? "OK 1234567890, UTC, \"$p\" -> \"$s\""
            : "FAIL 1234567890, UTC, \"$p\" -> " . var_export($s, true) . ", not \"$w\"";' "$@"
    intl_check "intl: Collator de_DE" '
        $c = new Collator("de_DE");
        $a = array("Zebra", "\xC3\x84pfel", "Ofen", "B\xC3\xA4r", "Apfel", "\xC3\x96sterreich", "Bar");
        $c->sort($a);
        $s = implode(" ", $a);
        $w = "Apfel \xC3\x84pfel Bar B\xC3\xA4r Ofen \xC3\x96sterreich Zebra";
        echo $s === $w ? "OK $s" : "FAIL $s, not $w";' "$@"
    # the time zone data: that of the ICU patch of azbsd (its TZVersion), and an offset
    # that changed after the data of ICU 76.1 (tz 2024b): Paraguay on -03 all year
    _tzv="$(sed -n 's/^+ *TZVersion { "\([0-9a-z]*\)" }.*$/\1/p' "$top"/azbsd/azbsd/files/deps/icu-*.patch 2> /dev/null | head -n 1)"
    if [ -z "$_tzv" ]; then
        skip "intl: the time zone data" "no TZVersion in $top/azbsd/azbsd/files/deps/icu-*.patch"
    else
        intl_check "intl: the time zone data" '
            $v = IntlTimeZone::getTZDataVersion();
            $f = new IntlDateFormatter("en_US", IntlDateFormatter::NONE, IntlDateFormatter::NONE,
                "America/Asuncion", IntlDateFormatter::GREGORIAN, "xxx");
            $o = $f->format(1782907200);
            echo ($v === "'"$_tzv"'" && $o === "-03:00")
                ? "OK tz $v (the ICU patch of azbsd), America/Asuncion on 01.07.2026: $o"
                : "FAIL tz $v (the ICU patch of azbsd: '"$_tzv"'), America/Asuncion on 01.07.2026: "
                    . var_export($o, true) . " (-03:00 since tz 2025a)";' "$@"
    fi
    # ICU 70 and later canonicalize the extensions of a tag to keywords
    # (sl_IT_NEDIS@a=kirti;x=xyz): a range matches it with an "@" after it
    intl_check "intl: locale_filter_matches() with keywords" '
        $c = locale_canonicalize("sl_IT_nedis-a-kirti-x-xyz");
        $r = locale_filter_matches("sl_IT_nedis-a-kirti-x-xyz", "sl_IT_Nedis", true);
        echo $r === true ? "OK sl_IT_Nedis matches $c (canonicalized)"
            : "FAIL sl_IT_Nedis does not match $c (canonicalized): " . var_export($r, true);' "$@"
    # bug #74484: MessageFormatter with more than 10 arguments
    intl_check "intl: MessageFormatter, 12 arguments" '
        $t = "{a} {b} {c} {d} {e} {f} {g} {h} {i} {j} {k} {l}";
        $s = MessageFormatter::formatMessage("en_US", $t, array_combine(str_split("abcdefghijkl"), range(1, 12)));
        $w = "1 2 3 4 5 6 7 8 9 10 11 12";
        echo $s === $w ? "OK \"$t\" -> \"$s\"" : "FAIL \"$t\" -> " . var_export($s, true) . ", not \"$w\"";' "$@"
}

# sshd_up: an sshd of the checks on 127.0.0.1 (/usr/sbin/sshd of the base system, a
# port, the host key, the key of root and the config of its own in $tmp/sshd: root
# by that key only, SFTP of sshd itself), started once, stopped by cleanup;
# sshd_port its port, sshd_why why there is none
sshd_port=""; sshd_why=""; sshd_tried=""
sshd_up() {
    if [ -n "$sshd_tried" ]; then [ -n "$sshd_port" ]; return; fi
    sshd_tried=1
    _d="$tmp/sshd"
    if [ ! -x /usr/sbin/sshd ] || ! command -v ssh-keygen > /dev/null 2>&1; then
        sshd_why="no /usr/sbin/sshd or ssh-keygen"; return 1
    fi
    if ! mkdir -p "$_d" || ! chmod 700 "$_d"; then sshd_why="cannot make $_d"; return 1; fi
    if ! ssh-keygen -q -t ed25519 -N "" -f "$_d/host_ed25519" > "$_d/keygen.log" 2>&1 < /dev/null ||
        ! ssh-keygen -q -t ecdsa -b 256 -m PEM -N "" -f "$_d/id_ecdsa" >> "$_d/keygen.log" 2>&1 < /dev/null ||
        ! cp "$_d/id_ecdsa.pub" "$_d/authorized_keys"; then
        sshd_why="ssh-keygen: $(last3 "$(cat "$_d/keygen.log")")"; return 1
    fi
    # the first free from 30000-39999 by the pid: in build-jail.yml the checks of PHP go at
    # the same time as the tests of the programs in the same jail (one 127.0.0.1), and no
    # test there listens in 30000-39999 (the ports of the tests: tools/test-programs.sh of
    # azsupport/azsupport, at its units); 20000-39999 before had 21211 of memcached and
    # 27117-27119 of mongodb of the test servers, 26432 and up of hiredis-depth
    _p=$((30000 + $$ % 10000))
    while nc -z 127.0.0.1 "$_p" 2> /dev/null; do _p=$((_p + 1)); done
    cat > "$_d/sshd_config" <<EOF
Port $_p
ListenAddress 127.0.0.1
HostKey $_d/host_ed25519
AuthorizedKeysFile $_d/authorized_keys
PidFile $sshd_pidf
PermitRootLogin prohibit-password
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
UsePAM no
StrictModes no
Subsystem sftp internal-sftp
EOF
    if ! /usr/sbin/sshd -f "$_d/sshd_config" -E "$_d/sshd.log" < /dev/null > /dev/null 2>&1; then
        sshd_why="sshd did not start: $(last3 "$(cat "$_d/sshd.log" 2> /dev/null)")"; return 1
    fi
    _i=0
    while ! nc -z 127.0.0.1 "$_p" 2> /dev/null; do
        _i=$((_i + 1))
        if [ "$_i" -gt 50 ]; then
            sshd_why="no sshd on 127.0.0.1:$_p after 10 s: $(last3 "$(cat "$_d/sshd.log" 2> /dev/null)")"; return 1
        fi
        sleep 0.2
    done
    sshd_port="$_p"
}

# sftp_check [<arguments of php>]: SFTP of ssh2 against the sshd of sshd_up, the
# SFTP resource in the URL: "ssh2.sftp://$sftp/..." with ssh2 0.13 (5.6; its
# "Resource id #N"), ssh2.sftp://<number>/... with 1.x: a file written, one read,
# ssh2_sftp_stat()
sftp_check() {
    _n="ssh2: SFTP, the resource in the URL"
    if ! sshd_up; then skip "$_n" "$sshd_why"; return; fi
    intl_check "$_n" '
        $d = "'"$tmp/sshd"'";
        $c = @ssh2_connect("127.0.0.1", '"$sshd_port"');
        if (!$c) { $e = error_get_last(); echo "FAIL ssh2_connect() to 127.0.0.1:'"$sshd_port"': " . ($e ? $e["message"] : "false"); exit; }
        if (!@ssh2_auth_pubkey_file($c, "root", "$d/id_ecdsa.pub", "$d/id_ecdsa")) {
            $e = error_get_last(); echo "FAIL ssh2_auth_pubkey_file() of root: " . ($e ? $e["message"] : "false"); exit;
        }
        $s = @ssh2_sftp($c);
        if (!$s) { echo "FAIL ssh2_sftp()"; exit; }
        $old = version_compare(phpversion("ssh2"), "1", "<");
        $u = $old ? "ssh2.sftp://$s" : "ssh2.sftp://" . intval($s);
        $w = "a file of check-php over SFTP\n";
        file_put_contents("$d/get.txt", $w);
        $n = @file_put_contents("$u$d/put.txt", $w);
        $r = @file_get_contents("$u$d/get.txt");
        $b = @file_get_contents("$d/put.txt");
        $t = @ssh2_sftp_stat($s, "$d/get.txt");
        $m = ssh2_methods_negotiated($c);
        $how = $old ? "ssh2.sftp://\$sftp/... (" . (string)$s . ")" : "ssh2.sftp://<number>/...";
        echo ($n === strlen($w) && $r === $w && $b === $w && $t && $t["size"] == strlen($w))
            ? "OK ssh2 " . phpversion("ssh2") . ", $how: written, read, stat; " . $m["kex"] . ", "
                . $m["client_to_server"]["crypt"] . ", " . $m["client_to_server"]["mac"]
            : "FAIL ssh2 " . phpversion("ssh2") . ", $how: written " . var_export($n, true) . ", read "
                . var_export($r, true) . ", the file written " . var_export($b, true) . ", stat " . var_export($t, true);' "$@"
}

# tls_check [<arguments of php>]: https:// from a server of the same php on
# 127.0.0.1 (a certificate of openssl req of the base system) that answers and
# closes without close_notify (stream_socket_shutdown(): a TCP shutdown); the
# client must get the body and no warning
tls_check() {
    _n="openssl: https:// from a server that closes without close_notify"
    _d="$tmp/tls"
    if ! mkdir -p "$_d"; then fail "$_n" "cannot make $_d"; return; fi
    if ! openssl req -x509 -newkey rsa:2048 -nodes -keyout "$_d/key.pem" -out "$_d/cert.pem" \
            -subj /CN=127.0.0.1 -days 2 > "$_d/req.log" 2>&1 < /dev/null; then
        skip "$_n" "openssl req of the base system: $(last3 "$(cat "$_d/req.log")")"; return
    fi
    "$php" -n -d "extension_dir=$extdir" "$@" -r '
        $d = "'"$_d"'";
        $x = stream_context_create(array("ssl" => array("local_cert" => "$d/cert.pem", "local_pk" => "$d/key.pem")));
        $s = stream_socket_server("tls://127.0.0.1:0", $no, $str, STREAM_SERVER_BIND | STREAM_SERVER_LISTEN, $x);
        if (!$s) { echo "no server: $str\n"; exit(1); }
        $a = stream_socket_get_name($s, false);
        file_put_contents("$d/port.new", substr($a, strrpos($a, ":") + 1));
        rename("$d/port.new", "$d/port");
        $c = @stream_socket_accept($s, 30);
        if (!$c) { echo "no client in 30 s\n"; exit(1); }
        while (($l = fgets($c)) !== false && rtrim($l) !== "") {}
        fwrite($c, "HTTP/1.0 200 OK\r\nContent-Type: text/plain\r\n\r\nno close_notify\n");
        stream_socket_shutdown($c, STREAM_SHUT_RDWR);
        sleep(1);' > "$_d/server.log" 2>&1 < /dev/null &
    tls_pid=$!
    _i=0
    while [ ! -s "$_d/port" ] && [ "$_i" -lt 50 ]; do sleep 0.2; _i=$((_i + 1)); done
    if [ -s "$_d/port" ]; then
        intl_check "$_n" '
            $p = trim(file_get_contents("'"$_d"'/port"));
            $x = stream_context_create(array("ssl" => array("verify_peer" => false, "verify_peer_name" => false)));
            $r = file_get_contents("https://127.0.0.1:$p/", false, $x);
            echo $r === "no close_notify\n" ? "OK the body from 127.0.0.1:$p, no warning"
                : "FAIL the body from 127.0.0.1:$p: " . var_export($r, true);' "$@"
    else
        fail "$_n" "the server of php$short did not start: $(last3 "$(cat "$_d/server.log")")"
    fi
    kill "$tls_pid" 2> /dev/null
    wait "$tls_pid" 2> /dev/null
    tls_pid=""
}

# the packages: the core, not the static PHP of azsupport-ports.sh in its place
pkg info -e "php$short" || fail "package php$short" "not installed"
if pkg info -e "php$short-static"; then
    fail "package php$short-static" "installed (the static PHP of azsupport-ports.sh has the files of php$short)"
fi
if ! runs "php$short -v" "$php" -v; then
    say "result: $nok ok, $nfail failed, $nskip skipped ($sum)"
    exit 1
fi
"$php" -m > "$tmp/m" 2> "$tmp/m.err" < /dev/null
if [ -s "$tmp/m.err" ]; then
    fail "php$short -m prints no warning" "$(last3 "$(cat "$tmp/m.err")")"
else
    ok "php$short -m prints no warning" "$(grep -c -v -e '^\[' -e '^$' "$tmp/m") modules"
fi
extdir="$("$P/bin/php-config$short" --extension-dir 2>/dev/null)"
if [ -z "$extdir" ]; then
    fail "php-config$short --extension-dir" "no answer"
    extdir="$P/lib/php/none"
fi

# The active lines of the ini files of conf.d, without that of swoole: openswoole
# is loaded with them, on its own
: > "$tmp/lines"
for i in "$etc"/conf.d/*.ini; do
    [ -f "$i" ] || continue
    case "${i##*/}" in ext-[0-9][0-9]-swoole.ini) continue ;; esac
    sed -n -E 's/^[[:space:]]*((zend_)?extension)[[:space:]]*=[[:space:]]*"?([^";[:space:]]*)"?.*$/\1=\3/p' "$i" >> "$tmp/lines"
done

# Per module package: its ini, the module in php -m
# the glob matches name-version too: php74-7.4.33_... is the core, not a module;
# php74-composer is Composer and php74-phpmyadmin52 phpMyAdmin (php74-phpmyadmin until
# 07.12.2026; php56-phpmyadmin49), not modules (the check of
# Composer is below); php74-fpm and php74-cgi are SAPIs (checked below, as the module of
# Apache, apache24-php74)
pkg query -g '%n' "php$short-*" 2>/dev/null |
    grep -v -x -e "php$short" -e "php$short-static" -e "php$short-composer" -e "php$short-phpmyadmin" \
        -e "php$short-phpmyadmin49" -e "php$short-phpmyadmin52" \
        -e "php$short-fpm" -e "php$short-cgi" | sort -u > "$tmp/pkgs"
[ -s "$tmp/pkgs" ] || skip "modules" "no package php$short-<module> installed"
intl_done=""
while read -r p; do
    s="$(pkg query '%Fp' "$p" | sed -n "s#^$etc/conf.d/\(ext-[0-9][0-9]-[^/]*\.ini\)\.sample\$#\1#p" | head -n 1)"
    if [ -z "$s" ]; then
        fail "ini of $p" "no $etc/conf.d/ext-<NN>-<module>.ini.sample among its files"
        continue
    fi
    nn="$(echo "$s" | sed 's/^ext-\([0-9][0-9]\)-.*/\1/')"
    mod="$(echo "$s" | sed 's/^ext-[0-9][0-9]-\(.*\)\.ini$/\1/')"
    ini="$etc/conf.d/$s"
    if [ ! -f "$ini" ]; then
        fail "ini of $p" "no $ini (the @sample of the package)"
        continue
    fi
    act="$(grep -E '^[[:space:]]*(zend_)?extension[[:space:]]*=' "$ini" | sed 's/[[:space:]]//g; s/"//g')"
    want="extension=$mod.so"; nnok="20 30"
    case "$mod" in
        opcache) want="zend_extension=opcache.so"; nnok=10 ;;
        ioncube) want="zend_extension=ioncube_loader.so"; nnok=05 ;;
        session) nnok=18 ;;
        openswoole) want="" ;;
    esac
    why=""
    case " $nnok " in *" $nn "*) ;; *) why="priority $nn, not $(echo "$nnok" | sed 's/ / or /');" ;; esac
    if [ -z "$want" ]; then
        because="swoole and openswoole define the same classes"
        [ -z "$act" ] || why="$why its line is on ($act), it must be off ($because);"
        grep -q "^;[[:space:]]*extension[[:space:]]*=[[:space:]]*\"\{0,1\}$mod\.so" "$ini" || why="$why no line ;extension=$mod.so;"
    else
        [ "$act" = "$want" ] || why="$why the line is '${act:-none}', not '$want';"
    fi
    if [ -n "$why" ]; then
        fail "ini of $p" "$s: $(printf '%s' "${why# }" | sed 's/;$//')"
    else
        ok "ini of $p" "$s: ${act:-;extension=$mod.so (off)}"
    fi
    mn="$mod"
    [ "$mod" = opcache ] && mn="Zend OPcache"
    [ "$mod" = ioncube ] && mn="the ionCube PHP Loader"
    if [ "$mod" = openswoole ]; then
        set --
        while read -r l; do set -- "$@" -d "$l"; done < "$tmp/lines"
        "$php" -n -d "extension_dir=$extdir" "$@" -d extension=openswoole.so -m > "$tmp/m-os" 2>&1 < /dev/null
        if has_module "$tmp/m-os" openswoole; then
            ok "openswoole in php$short -m" "with the modules of conf.d but swoole, and extension=openswoole.so"
        else
            fail "openswoole in php$short -m" "with the modules of conf.d but swoole: $(last3 "$(grep -v '^\[' "$tmp/m-os")")"
        fi
    elif [ "$mod" = gmagick ]; then
        # on in conf.d, next to imagick when phpXY-imagick7 or -imagick6 is installed (the
        # GraphicsMagick of the overlay exports every name with the prefix Gm, and imagick no
        # longer refuses gmagick: 08.12.2026); and on in its CLI profile (etc/php74-gmagick,
        # made when the package is installed), with imagick off there
        if ! has_module "$tmp/m" gmagick; then
            fail "gmagick in php$short -m" "$p is installed, php$short -m has no gmagick"
        elif pkg query -g '%n' "php$short-imagick*" 2> /dev/null | grep -q . && ! has_module "$tmp/m" imagick; then
            fail "gmagick in php$short -m" "next to $(pkg query -g '%n' "php$short-imagick*" | tr '\n' ' ')php$short -m has gmagick and not imagick"
        else
            ok "gmagick in php$short -m" "$p$(has_module "$tmp/m" imagick && echo ', next to imagick')"
        fi
        pf="$P/bin/php$short-profile"
        if [ ! -x "$pf" ]; then
            fail "gmagick in php$short-profile gmagick -m" "no $pf"
        elif [ ! -d "$P/etc/php$short-gmagick" ]; then
            fail "gmagick in php$short-profile gmagick -m" "no profile $P/etc/php$short-gmagick (the install of $p makes it)"
        else
            "$pf" gmagick -m > "$tmp/m-gm" 2>&1 < /dev/null
            if has_module "$tmp/m-gm" gmagick && ! has_module "$tmp/m-gm" imagick; then
                ok "gmagick in php$short-profile gmagick -m" "gmagick on, imagick off ($P/etc/php$short-gmagick)"
            elif has_module "$tmp/m-gm" gmagick; then
                fail "gmagick in php$short-profile gmagick -m" "imagick is on there too"
            else
                fail "gmagick in php$short-profile gmagick -m" "no gmagick: $(last3 "$(grep -v '^\[' "$tmp/m-gm")")"
            fi
        fi
    elif has_module "$tmp/m" "$mn"; then
        ok "$mod in php$short -m" "$p"
    else
        fail "$mod in php$short -m" "$p is installed, php$short -m has no $mn"
    fi
    # The module with php -n and only the modules of the packages it depends on,
    # theirs first, under LD_BIND_NOW=1 with the same files in LD_PRELOAD
    set --; pre=""; with=""
    for q in $(dep_order "$p" | awk '!s[$0]++'); do
        qm="$mod"
        [ "$q" = "$p" ] || qm="$(mod_of "$q")"
        [ -n "$qm" ] || continue
        qf="$qm.so"
        case "$qm" in
            opcache) set -- "$@" -d zend_extension=opcache.so ;;
            ioncube) qf=ioncube_loader.so; set -- "$@" -d zend_extension=ioncube_loader.so ;;
            *) set -- "$@" -d "extension=$qm.so" ;;
        esac
        pre="$pre${pre:+ }$extdir/$qf"; with="$with${with:+, }$qf"
    done
    bn="$mod.so with LD_BIND_NOW=1"
    [ "$mod" = ioncube ] && bn="ioncube_loader.so with LD_BIND_NOW=1"
    LD_BIND_NOW=1 LD_PRELOAD="$pre" "$php" -n -d "extension_dir=$extdir" "$@" -m \
        > "$tmp/m-b" 2> "$tmp/m-b.err" < /dev/null
    st=$?
    e="$(cat "$tmp/m-b.err")"
    if [ "$st" != 0 ]; then
        fail "$bn" "exit $st: $(last3 "${e:-$(cat "$tmp/m-b")}")"
    elif [ -n "$e" ]; then
        fail "$bn" "$(last3 "$e")"
    elif ! has_module "$tmp/m-b" "$mn"; then
        fail "$bn" "php$short -n with $with lists no $mn"
    else
        ok "$bn" "php$short -n with $with"
    fi
    # intl: its functions on the data of ICU, with php -n and the same modules
    if [ "$mod" = intl ]; then
        intl_checks "$@"; intl_done=1
    fi
    # ssh2: the key exchange with the sshd of this machine (the VM has one): libssh2
    # of azbsd with the OpenSSL of security/openssl of this tree; curl: SCP and SFTP among its
    # protocols (libcurl.so.4 of the package curl, with libssh2); the same way as intl
    if [ "$mod" = ssh2 ]; then
        if nc -z -w 5 127.0.0.1 22 2>/dev/null; then
            intl_check "ssh2: the handshake with the sshd here" '
                $c = @ssh2_connect("127.0.0.1", 22);
                $e = error_get_last();
                echo $c ? "OK ssh2 " . phpversion("ssh2") . ", the host key (MD5) " . ssh2_fingerprint($c)
                    : "FAIL ssh2_connect: " . ($e ? $e["message"] : "false");' "$@"
        else
            skip "ssh2: the handshake with the sshd here" "no sshd on 127.0.0.1:22"
        fi
        sftp_check "$@"
    fi
    # gd: the libgd of azbsd in every version (5.6 too, aZ 11.11.2026: not the bundled
    # one), imageantialias() with it (5.6: compat-gd-external.patch of the fork): a
    # line with pixels between black and white; no XPM (aZ 11.11.2026); a PNG
    if [ "$mod" = gd ]; then
        intl_check "gd: the libgd of azbsd, imageantialias(), no XPM, PNG" '
            $i = gd_info();
            $im = imagecreatetruecolor(32, 32);
            $aa = function_exists("imageantialias") && imageantialias($im, true);
            imageline($im, 0, 0, 31, 20, imagecolorallocate($im, 255, 255, 255));
            $c = imagecolorsforindex($im, imagecolorat($im, 16, 10));
            ob_start(); imagepng($im); $p = ob_get_clean();
            $b = defined("GD_BUNDLED") ? GD_BUNDLED : -1;
            $x = !empty($i["XPM Support"]);
            echo ($b === 0 && $aa && $c["red"] > 0 && $c["red"] < 255 && !$x && substr($p, 0, 8) === "\x89PNG\r\n\x1a\n")
                ? "OK GD " . $i["GD Version"] . " (GD_BUNDLED 0), antialiased (pixel 16,10: " . $c["red"] . "), no XPM, a PNG of " . strlen($p) . " bytes"
                : "FAIL GD " . $i["GD Version"] . ", GD_BUNDLED " . $b . ", imageantialias " . ($aa ? "yes" : "no")
                    . ", pixel 16,10: " . $c["red"] . ", XPM " . ($x ? "yes" : "no") . ", PNG " . bin2hex(substr($p, 0, 8));' "$@"
        # imagerotate() of a palette image (libgd #810: by 180 degrees libgd destroyed
        # the image of the caller and rotated it then; #929: by 45 degrees with
        # IMG_NEAREST_NEIGHBOUR it read the truecolor pixels of a palette image): by 0
        # its truecolor copy, by 180 the red corner at the other end, by 45 with
        # IMG_NEAREST_NEIGHBOUR a truecolor image of the frame of the libgd (GD_MAJOR_VERSION,
        # GD_MINOR_VERSION), the image of the caller unchanged. The frame of a rotation:
        # libgd 2.3 the extent rounded up, ceil(max - min) (36x36: x -14.14..21.21, y
        # 0..35.36); libgd 2.4 (master since 8ef09c0b, 28.05.2026) the pixels the rotated
        # corners reach, ceil(max) - floor(min) (37x36: x -15..22): the same pixels and one
        # column of the background more. libgd asserts that frame in its own test
        # (tests/gdimagerotate/gd223.c, b941ecd9: 64x64 by 45 is 92x91), php-src master
        # took it for its tests (d826d4948: bug73272.png 138x137, gd223.png 92x91)
        intl_check "gd: imagerotate() of a palette image" '
            $p = imagecreate(30, 20);
            $bg = imagecolorallocate($p, 255, 255, 255);
            $fg = imagecolorallocate($p, 255, 0, 0);
            imagefilledrectangle($p, 0, 0, 9, 4, $fg);
            $z = imagerotate($p, 0, $bg);
            $a = imagerotate($p, 180, $bg);
            imagesetinterpolation($p, IMG_NEAREST_NEIGHBOUR);
            $n = imagerotate($p, 45, $bg);
            $c = $a ? imagecolorsforindex($a, imagecolorat($a, 29, 19)) : array("red" => -1, "green" => -1);
            $s = imagecolorsforindex($p, imagecolorat($p, 0, 0));
            $g = array(
                "0" => $z ? (imageistruecolor($z) ? "truecolor " : "palette ") . imagesx($z) . "x" . imagesy($z) : "false",
                "180" => $a ? imagesx($a) . "x" . imagesy($a) . ", 29,19 " . $c["red"] . "/" . $c["green"] : "false",
                "45 NN" => $n ? (imageistruecolor($n) ? "truecolor " : "palette ") . imagesx($n) . "x" . imagesy($n) : "false",
                "the source 0,0" => $s["red"] . "/" . $s["green"]);
            $gv = defined("GD_MAJOR_VERSION") && defined("GD_MINOR_VERSION") ? GD_MAJOR_VERSION . "." . GD_MINOR_VERSION : "unknown";
            $f = version_compare($gv, "2.4", ">=") ? "truecolor 37x36" : "truecolor 36x36";
            $w = array("0" => "truecolor 30x20", "180" => "30x20, 29,19 255/0", "45 NN" => $f,
                "the source 0,0" => "255/0");
            $t = array();
            foreach ($g as $k => $v) { $t[] = "$k: $v"; }
            echo $g === $w ? "OK " . implode("; ", $t) . " (the frame of libgd $gv)"
                : "FAIL " . implode("; ", $t) . " (wanted with libgd $gv: 0: truecolor 30x20; 180: 30x20, 29,19 255/0; 45 NN: $f; the source 0,0: 255/0)";' "$@"
    fi
    # xsl: fragments of results in variables, exsl:node-set() of them, a local fragment
    # per call of a template, key() on a fragment, 50 times (libxslt of azbsd: its
    # fragments in lists of their own since CVE-2025-10911)
    if [ "$mod" = xsl ]; then
        intl_check "xsl: result tree fragments, exsl:node-set(), key()" '
            $x = new DOMDocument();
            $x->loadXML("<xsl:stylesheet version=\"1.0\" xmlns:xsl=\"http://www.w3.org/1999/XSL/Transform\""
                . " xmlns:exsl=\"http://exslt.org/common\" exclude-result-prefixes=\"exsl\">"
                . "<xsl:output method=\"text\"/><xsl:key name=\"k\" match=\"i\" use=\"@k\"/>"
                . "<xsl:variable name=\"g\"><i k=\"b\">2</i><i k=\"a\">1</i><i k=\"c\">3</i></xsl:variable>"
                . "<xsl:template name=\"sq\"><xsl:param name=\"n\"/><xsl:variable name=\"t\"><v>"
                . "<xsl:value-of select=\"\$n * \$n\"/></v></xsl:variable><xsl:value-of select=\"exsl:node-set(\$t)/v\"/></xsl:template>"
                . "<xsl:template match=\"/\"><xsl:for-each select=\"exsl:node-set(\$g)/i\"><xsl:sort select=\"@k\"/>"
                . "<xsl:call-template name=\"sq\"><xsl:with-param name=\"n\" select=\".\"/></xsl:call-template>"
                . "<xsl:text> </xsl:text></xsl:for-each><xsl:for-each select=\"exsl:node-set(\$g)\">"
                . "<xsl:value-of select=\"key(&apos;k&apos;, &apos;c&apos;)\"/></xsl:for-each></xsl:template></xsl:stylesheet>");
            $p = new XSLTProcessor();
            $p->importStylesheet($x);
            $d = new DOMDocument();
            $d->loadXML("<r/>");
            $o = array();
            for ($i = 0; $i < 50; $i++) { $o[(string)$p->transformToXML($d)] = 1; }
            $o = array_keys($o);
            echo $o === array("1 4 9 3") ? "OK 50 transformations: \"1 4 9 3\", libxslt " . LIBXSLT_DOTTED_VERSION
                : "FAIL " . var_export($o, true) . ", not \"1 4 9 3\"";' "$@"
    fi
    # openssl: a peer that closes without close_notify
    if [ "$mod" = openssl ]; then
        tls_check "$@"
    fi
    if [ "$mod" = curl ]; then
        intl_check "curl: SCP and SFTP" '
            $v = curl_version();
            echo in_array("scp", $v["protocols"]) && in_array("sftp", $v["protocols"])
                ? "OK scp sftp, " . (isset($v["libssh_version"]) ? $v["libssh_version"] : "libssh2")
                : "FAIL protocols: " . implode(" ", $v["protocols"]);' "$@"
    fi
    # the modules with a variant with OpenSSL: with it in phpXY-<module>-openssl,
    # without it in phpXY-<module> (swoole 6.2 of 8.2 and later: phpXY-swoole only,
    # with it)
    case "$mod" in
        ftp|mysqlnd|swoole|openswoole)
            sw=no
            case "$p" in *-openssl) sw=yes ;; esac
            [ "$mod" = swoole ] && case "$ver" in 8.[2-9]) sw=yes ;; esac
            case "$mod" in
                ftp) sc='$s = function_exists("ftp_ssl_connect"); $w = "ftp_ssl_connect()";' ;;
                mysqlnd) sc='ob_start(); phpinfo(INFO_MODULES); $s = strpos(ob_get_clean(), "auth_plugin_sha256_password") !== false;
                    $w = "the login sha256_password";' ;;
                *) sc='$s = defined("SWOOLE_SSL"); $w = "SWOOLE_SSL";' ;;
            esac
            intl_check "$mod: OpenSSL $sw ($p)" "$sc"'
                $g = $s ? "yes" : "no";
                echo $g === "'"$sw"'" ? "OK $w: " . ($s ? "there" : "not there")
                    : "FAIL $w: " . ($s ? "there" : "not there") . ", OpenSSL '"$sw"' wanted";' "$@" ;;
    esac
done < "$tmp/pkgs"
[ -n "$intl_done" ] || skip "intl" "the package php$short-intl is not installed"

# The libraries of the modules and of the programs
n=0
for so in "$extdir"/*.so; do
    [ -f "$so" ] || continue
    elf_libs "$so"; n=$((n + 1))
done
[ "$n" -gt 0 ] || skip "libraries of the modules" "no module in $extdir"
for f in "$php" "$P/bin/php$short-cgi" "$fpm"; do
    [ -f "$f" ] && elf_libs "$f"
done

# The compiler of the programs (GCC) and of the modules (that of the azbsd_cc of
# their packages)
for f in "$php" "$P/bin/php$short-cgi" "$fpm"; do
    [ -f "$f" ] && cc_check "$f" gcc
done
for so in "$extdir"/*.so; do
    [ -f "$so" ] || continue
    case "${so##*/}" in
        ioncube_loader.so)
            # the binary of ionCube (devel/phpXY-ioncube), built on FreeBSD 11, not
            # here: no annotation azbsd_cc to hold it against
            ok "compiler of ${so#"$P"/}" "the binary of ionCube: $(readelf -p .comment "$so" 2>/dev/null | sed -n 's/^ *\[ *[0-9a-fA-F]*\] *//p' | grep -v '^\$FreeBSD' | sort -u | tr '\n' ' ' | sed 's/ *$//'), $(readelf -p .comment "$so" 2>/dev/null | sed -n 's#.*\$FreeBSD: \([a-z]*/[0-9.]*\)/.*#\1#p' | head -n 1)" ;;
        *) cc_check "$so" ;;
    esac
done

# php-fpm -t with the configs of the package (their @sample lines)
if [ ! -x "$fpm" ]; then
    skip "php$short-fpm -t" "no $fpm (the package php$short-fpm is not installed)"
elif [ ! -f "$etc/php-fpm.conf" ]; then
    fail "php$short-fpm -t" "no $etc/php-fpm.conf (the @sample of php$short-fpm)"
else
    [ -f "$etc/php-fpm.d/www.conf" ] || say "note: no $etc/php-fpm.d/www.conf (the @sample of the package)"
    runs "php$short-fpm -t" "$fpm" -t
fi

# Apache with apache24-phpXY: its sample as modules.d/280_mod_phpXY.conf (removed again),
# apachectl -t and the module among those Apache loads (-D DUMP_MODULES)
an="apachectl -t with libphp$short.so"
ac="$P/sbin/apachectl"
if ! pkg info -e "apache24-php$short"; then
    skip "$an" "the package apache24-php$short is not installed"
elif [ ! -x "$ac" ]; then
    fail "$an" "no $ac (the package apache24)"
elif [ ! -f "$modso" ] || [ ! -f "$modsample" ]; then
    fail "$an" "apache24-php$short is installed without $modso or $modsample"
else
    elf_libs "$modso"
    cc_check "$modso" gcc
    c="${modsample%.sample}"
    go=1
    if [ -f "$c" ]; then
        say "note: $c is there already: checked as it is, not removed"
    elif [ "$(id -u)" != 0 ]; then
        skip "$an" "not root: cannot copy the sample into ${c%/*}"; go=""
    elif cp "$modsample" "$c"; then
        apconf="$c"
    else
        fail "$an" "cannot copy $modsample to $c"; go=""
    fi
    if [ -n "$go" ]; then
        if o="$("$ac" -t -D DUMP_MODULES 2>&1 < /dev/null)"; then
            if printf '%s\n' "$o" | grep -q "^ *$apmod "; then
                ok "$an" "$apmod among $(printf '%s\n' "$o" | grep -c '_module ') modules, $(printf '%s\n' "$o" | grep 'Syntax' | head -n 1)"
            else
                fail "$an" "Syntax OK, but $apmod is not among the modules Apache loads (does httpd.conf include modules.d/[0-9][0-9][0-9]_*.conf?)"
            fi
        else
            fail "$an" "$(last3 "$o")"
        fi
    fi
    if [ -n "$apconf" ]; then rm -f "$apconf"; apconf=""; fi
fi

# Composer (devel/phpXY-composer, 15.11.2026): bin/composerXY runs its phar with
# bin/phpXY; its version, that of the port (DISTVERSION of devel/php84-composer, whose
# slaves are those of 7.4 to 8.3, and of devel/php56-composer: not written here, which
# failed every PHP when the ports went to 2.11.3 and 2.2.33, build-jail.yml
# 45579971348), and an autoloader made offline for a project of its own, loaded by phpXY
cmp="$P/bin/composer$short"
if [ -x "$cmp" ]; then
    cport=php84-composer; [ "$short" = 56 ] && cport=php56-composer
    cw="$(sed -n 's/^DISTVERSION?*=[[:space:]]*//p' "$(dirname "$0")/../devel/$cport/Makefile" 2>/dev/null | head -n 1)"
    o="$(COMPOSER_HOME="$tmp/composer-home" COMPOSER_ALLOW_SUPERUSER=1 "$cmp" --no-ansi --version 2>&1 < /dev/null)"
    if [ -z "$cw" ]; then fail "composer$short" "no DISTVERSION in devel/$cport/Makefile of this tree ($(first "$o"))"
    else case "$o" in *"Composer version $cw "*) ok "composer$short" "$(first "$o")" ;; *) fail "composer$short" "not $cw: $(last3 "$o")" ;; esac; fi
    mkdir -p "$tmp/composer-t/src"
    printf '{"name": "azbsd/t", "autoload": {"psr-4": {"Az\\\\T\\\\": "src/"}}}\n' > "$tmp/composer-t/composer.json"
    printf '<?php\nnamespace Az\\T;\nclass A { const V = "composer of azbsd"; }\n' > "$tmp/composer-t/src/A.php"
    o="$(cd "$tmp/composer-t" && COMPOSER_HOME="$tmp/composer-home" COMPOSER_ALLOW_SUPERUSER=1 "$cmp" --no-ansi --no-interaction dump-autoload 2>&1 < /dev/null)"
    r="$("$php" -r 'require $argv[1]; echo \Az\T\A::V;' "$tmp/composer-t/vendor/autoload.php" 2>&1 < /dev/null)"
    if [ "$r" = "composer of azbsd" ]; then ok "composer$short dump-autoload" "a class of PSR-4 loaded by its autoloader"
    else fail "composer$short dump-autoload" "$(last3 "$o $r")"; fi
else
    skip "composer$short" "no $cmp"
fi

# The time of Zend/bench.php without OPcache, a note (no check): the script of
# the release tarball of the version (the newest of distfiles/php), with php -n
pv="$("$php" -n -r 'echo PHP_VERSION;' 2> /dev/null < /dev/null)"
tb="$(ls "$distphp"/php-"$pv"-fbsd-*.tar.xz 2> /dev/null | sort | tail -n 1)"
bm=""
[ -n "$tb" ] && bm="$(tar -tf "$tb" 2> /dev/null | grep -m 1 '^[^/]*/Zend/bench\.php$')"
if [ -n "${CHECK_TAG:-}" ]; then
    say "note: no time of Zend/bench.php with CHECK_TAG: the core is that of check-php-$ver.txt"
elif [ -z "$tb" ]; then
    say "note: no time of Zend/bench.php: no php-${pv:-?}-fbsd-*.tar.xz in $distphp"
elif [ -z "$bm" ]; then
    say "note: no time of Zend/bench.php: ${tb##*/} has no Zend/bench.php"
elif ! tar -xOf "$tb" "$bm" > "$tmp/bench.php" 2> /dev/null; then
    say "note: no time of Zend/bench.php: it does not unpack from ${tb##*/}"
else
    o="$("$php" -n "$tmp/bench.php" 2>&1 < /dev/null)"
    t="$(printf '%s\n' "$o" | sed -n 's/^Total[[:space:]]*\([0-9][0-9.]*\).*$/\1/p' | tail -n 1)"
    if [ -n "$t" ]; then
        say "note: Zend/bench.php without OPcache (php$short -n): Total $t s (the script of ${tb##*/})"
    else
        say "note: no time of Zend/bench.php: php$short -n $bm printed no Total: $(last3 "$o")"
    fi
fi

say "result: $nok ok, $nfail failed, $nskip skipped ($sum)"
[ "$nfail" = 0 ] || exit 1
exit 0
