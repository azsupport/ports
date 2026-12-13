#!/bin/sh
# azbsd-copyright.sh - the line of aZsupport.com in the configuration files of a package
# (aZ, 07.12.2026: every configuration file our packages install carries it, those of the
# programs too, those a port only copies or changes in its build; the scripts of the users
# and groups as well). The files of a stage that have no line of aZsupport.com get one in
# the syntax of their comments:
#   "From <program>. Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com" (the form of the
#   files of others), <program> the PORTNAME of the port (AZBSD_CONFIG_FROM);
#   the scripts users-groups-install.sh and users-groups-deinstall.sh that bsd.port.mk
#   writes from the UIDs and GIDs of the ports tree: "From the FreeBSD ports
#   (BSD-2-Clause). Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com".
# A file that has a line of aZsupport.com already (the forms of tools/check-tree.sh: ours,
# ours on a file of the FreeBSD ports, a file of others) stays as it is.
#
# The configuration files: the files of the plist under etc/ of the prefix and under /etc,
# its files *.sample, the files of its @sample lines (the first path of each), and those
# AZBSD_CONFIG_FILES names (patterns of sh, relative to the prefix: the templates of
# vm-bhyve). Not a regular file (a symbolic link: its target is a file of its own), an
# empty file, a binary one (a NUL byte), a document (*LICENSE*, COPYING*, README* and the
# like: LICENSE and TLS_LICENSE of Postfix in etc/postfix) and the formats without comments
# (JSON, certificates, unicode.mapping of ModSecurity): as they are, listed.
#
# The syntax of a file, the first that applies:
#   AZBSD_CONFIG_SYNTAX: "<pattern>:<syntax> ..." of the port (patterns of sh,
#     relative to the prefix);
#   its first line: "#!" (a script: hash, after that line), "<?xml" (xml, after the
#     declaration), "<?php" (slash, after that line);
#   its name without .sample, .dist, .default, .example, .orig, .new, -sample and -dist, for
#     the formats of one syntax: .json (none), .xml .xsl .xslt .xsd .svg .html .htm .xhtml
#     .rdf (xml), .lua .sql (dash), .css .h .c (cblock), .erl .hrl (percent), .vim (quote),
#     .js .mjs .cjs .json5 (slash), .pem .crt .key .der .csr (none), the zone files .db
#     .zone .rev .hint .hints named.root named.ca (semicolon), unicode.mapping of ModSecurity
#     (none);
#   its own comments: the first line that begins with #, ;, //, <!--, /*, %, or -- and a
#     blank (after blanks): that syntax (an .ini of GLib, Midnight Commander, has #, one of
#     PHP ;; psqlrc --);
#   .ini without comments: semicolon; XML without the declaration and comments (its first
#     line <!DOCTYPE or an element; not a .conf .cnf .cfg, Apache's <IfModule): xml;
#   JSON without comments (its text begins with "{", or with "[" and a value): none;
#   the rest under etc/ or /etc, and .conf .cnf .cf .cfg .rc .sh .csh .bash .pl .py .rb
#     .tcl .yml .yaml .toml .properties .desktop .service .types .ucl: hash;
#   else: unknown, as it is, listed (a FAIL of the test of the packages).
# The syntaxes: hash "# ", semicolon "; ", slash "// ", dash "-- ", percent "% ",
# quote '" ', bang "! ", xml "<!-- ... -->", cblock "/* ... */", none (no line). The
# line goes first, but after a first line "#!", "<?php" or "<?xml ...?>" (its end), and
# after a byte order mark; the rest of the file stays byte for byte, its mode and owner
# too (the file is written in place).
#
# Usage:
#   sh azbsd-copyright.sh stage <stage dir> <prefix> <plist> <program> [<work dir>]
#     the stage of a port (Mk/bsd.overlay.mk, azbsd-copyright); the scripts of the users
#     and groups in <work dir>. A line a file: "added <syntax> <path>", "has <path>",
#     "skip <why> <path>", "unknown <path>".
#   sh azbsd-copyright.sh check <root> <prefix>
#     a package unpacked into <root> (the test of the packages, tests/ports of
#     azsupport/azsupport): its files under <root><prefix>/etc and <root>/etc and its files
#     *.sample: "ok <path>", "skip <why> <path>", "missing <syntax> <path>", "unknown
#     <path>"; exit status 1 with a missing or unknown file.
# Environment: AZBSD_CONFIG_SYNTAX, AZBSD_CONFIG_FILES, AZBSD_CONFIG_SKIP
# (patterns of files left as they are, relative to the prefix, with the reason in the
# Makefile of the port).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
LC_ALL=C; export LC_ALL
bom="$(printf '\357\273\277')"
cr="$(printf '\r')"
marker='aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com'
dist='Distributed by aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com'
ports_line="From the FreeBSD ports (BSD-2-Clause). $dist"

# line1 <file>: its first line without a byte order mark and a carriage return
line1() {
    _l="$(head -n 1 "$1" | tr -d "$cr")"
    printf '%s' "${_l#"$bom"}"
}

# where <file>: where the line goes: 0 first, 1 after the first line ("#!", "<?php"),
# x after the end of the XML declaration
where() {
    case "$(line1 "$1")" in
        '#!'* | '<?php'*) echo 1 ;;
        '<?xml'*) echo x ;;
        *) echo 0 ;;
    esac
}

# syntax <file> <path relative to the prefix>: the syntax of its comments
syntax() {
    _f="$1"; _r="$2"
    for _o in ${AZBSD_CONFIG_SYNTAX:-}; do
        # shellcheck disable=SC2254
        case "$_r" in ${_o%:*}) echo "${_o##*:}"; return ;; esac
    done
    case "$(line1 "$_f")" in
        '#!'*) echo hash; return ;;
        '<?xml'*) echo xml; return ;;
        '<?php'*) echo slash; return ;;
    esac
    _n="${_r##*/}"
    for _s in .sample .dist .default .example .orig .new -sample -dist; do _n="${_n%"$_s"}"; done
    # the formats that have one syntax of comments whatever the file has
    case "$_n" in
        *.json) echo none; return ;;
        *.xml | *.xsl | *.xslt | *.xsd | *.svg | *.html | *.htm | *.xhtml | *.rdf) echo xml; return ;;
        *.lua | *.sql) echo dash; return ;;
        *.css | *.h | *.c) echo cblock; return ;;
        *.erl | *.hrl) echo percent; return ;;
        *.vim) echo quote; return ;;
        *.js | *.mjs | *.cjs | *.json5) echo slash; return ;;
        *.pem | *.crt | *.key | *.der | *.csr) echo none; return ;;
        *.db | *.zone | *.rev | *.hint | *.hints | named.root | named.ca) echo semicolon; return ;;
        # the code pages of ModSecurity (SecUnicodeMapFile): a table without comments
        unicode.mapping) echo none; return ;;
    esac
    # the comments of the file itself (an .ini of GLib has #, one of PHP ;)
    _c="$(sed -n -E 's,^[[:space:]]*(#|;|//|<!--|/\*|%|--[[:space:]]|--$).*,\1,p' "$_f" | head -n 1)"
    case "$_c" in
        '#') echo hash; return ;;
        --*) echo dash; return ;;
        ';') echo semicolon; return ;;
        '//') echo slash; return ;;
        '<!--') echo xml; return ;;
        '/*') echo cblock; return ;;
        '%') echo percent; return ;;
    esac
    case "$_n" in
        *.ini) echo semicolon; return ;;
        # a .conf that begins with < is Apache's (<IfModule ...>), whose comments are #
        *.conf | *.cnf | *.cfg) ;;
        # XML without the declaration and without comments (<!DOCTYPE, an element)
        *) case "$(line1 "$_f")" in '<'[A-Za-z!]*) echo xml; return ;; esac ;;
    esac
    # JSON without comments: an object, or an array of values (not "[section]" of INI)
    if tr -d ' \t\r\n' < "$_f" | head -c 2 | grep -q -E '^(\{|\[[][{["0-9-]|\[$)'; then echo none; return; fi
    case "$_r" in
        etc/* | /etc/*) echo hash; return ;;
    esac
    case "$_n" in
        *.conf | *.cnf | *.cf | *.cfg | *.rc | *.sh | *.csh | *.bash | *.pl | *.py | *.rb | *.tcl | \
        *.yml | *.yaml | *.toml | *.properties | *.desktop | *.service | *.types | *.ucl) echo hash; return ;;
    esac
    echo unknown
}

# comment <syntax> <text>: the line in that syntax
comment() {
    case "$1" in
        hash) printf '# %s' "$2" ;;
        semicolon) printf '; %s' "$2" ;;
        slash) printf '// %s' "$2" ;;
        dash) printf '%s %s' '--' "$2" ;;
        percent) printf '%% %s' "$2" ;;
        quote) printf '" %s' "$2" ;;
        bang) printf '! %s' "$2" ;;
        xml) printf '<!-- %s -->' "$2" ;;
        cblock) printf '/* %s */' "$2" ;;
    esac
}

# skipwhy <file>: why a file gets no line ("" when it may), whatever its syntax: a link, not
# a file, empty, binary, or a document beside the configuration files (a licence as its
# authors wrote it, a README)
skipwhy() {
    case "${1##*/}" in
        *LICENSE* | *LICENCE* | COPYING* | COPYRIGHT* | NOTICE* | README* | AUTHORS* | ChangeLog*) echo document; return ;;
    esac
    if [ -L "$1" ]; then echo link
    elif [ ! -f "$1" ]; then echo "not-a-file"
    elif [ ! -s "$1" ]; then echo empty
    elif ! tr -d '\000' < "$1" | cmp -s - "$1"; then echo binary
    fi
}

# insert <file> <syntax> <where> <text>: the line into the file, in place
insert() {
    _f="$1"; _t="$(mktemp "${TMPDIR:-/tmp}/azbsd-copyright.XXXXXX")" || return 1
    _line="$(comment "$2" "$4")"
    # CRLF files keep CRLF; a byte order mark stays first
    _eol=''; head -n 1 "$_f" | grep -q "$cr\$" && _eol="$cr"
    _bom=0; [ "$(head -c 3 "$_f")" = "$bom" ] && _bom=1
    _n=0
    case "$3" in
        1) _n=1 ;;
        x) _n="$(awk '/\?>/ { print NR; exit }' "$_f")"; [ -n "$_n" ] || _n=1 ;;
    esac
    {
        if [ "$_n" = 0 ]; then
            [ "$_bom" = 1 ] && head -c 3 "$_f"
            printf '%s%s\n' "$_line" "$_eol"
            if [ "$_bom" = 1 ]; then tail -c +4 "$_f"; else cat "$_f"; fi
        else
            head -n "$_n" "$_f"
            # a file of one line without its newline
            [ "$(head -n "$_n" "$_f" | tail -c 1 | od -An -tx1 | tr -d ' \n')" = 0a ] || printf '%s\n' "$_eol"
            printf '%s%s\n' "$_line" "$_eol"
            tail -n +"$((_n + 1))" "$_f"
        fi
    } > "$_t" || { rm -f "$_t"; return 1; }
    # a file installed read-only (INSTALL_DATA: 0444) is written as its owner, then read-only again
    _ro=0; [ -w "$_f" ] || { _ro=1; chmod u+w "$_f" || { rm -f "$_t"; return 1; }; }
    cat "$_t" > "$_f"
    _rc=$?
    [ "$_ro" = 1 ] && chmod u-w "$_f"
    rm -f "$_t"
    return "$_rc"
}

# the configuration files of a plist (paths as the plist has them, relative to the prefix
# or absolute): files under etc/ and /etc, the first path of each @sample
plist_configs() {
    awk '
        /^@sample/ { sub(/^@sample(\([^)]*\))?[ \t]+/, ""); n = split($0, a, /[ \t]+/); if (a[1] != "") print a[1]; next }
        /^@\(/ { sub(/^@\([^)]*\)[ \t]+/, "") }
        /^@/ { next }
        /^etc\// || /^\/etc\// || /\.sample$/ { print }
    ' "$1" | sort -u
}

stage() {
    st="$1"; pfx="$2"; pl="$3"; from="$4"; wd="${5:-}"
    text="From $from. $dist"
    {
        plist_configs "$pl"
        for _g in ${AZBSD_CONFIG_FILES:-}; do
            # shellcheck disable=SC2086
            (cd "$st$pfx" 2> /dev/null && for _x in $_g; do [ -e "$_x" ] && echo "$_x"; done)
        done
    } | sort -u | while IFS= read -r r; do
        case "$r" in /*) f="$st$r" ;; *) f="$st$pfx/$r" ;; esac
        skip=""
        for _g in ${AZBSD_CONFIG_SKIP:-}; do
            # shellcheck disable=SC2254
            case "$r" in $_g) skip=port ;; esac
        done
        [ -n "$skip" ] && { echo "skip port $r"; continue; }
        [ -e "$f" ] || [ -L "$f" ] || { echo "skip absent $r"; continue; }
        w="$(skipwhy "$f")"
        [ -n "$w" ] && { echo "skip $w $r"; continue; }
        grep -q -F "$marker" "$f" && { echo "has $r"; continue; }
        s="$(syntax "$f" "$r")"
        case "$s" in
            none) echo "skip no-comments $r"; continue ;;
            unknown) echo "unknown $r"; continue ;;
        esac
        if insert "$f" "$s" "$(where "$f")" "$text"; then echo "added $s $r"; else echo "failed $r"; fi
    done
    # the scripts of the users and groups (bsd.port.mk, create-users-groups)
    if [ -n "$wd" ]; then
        for u in "$wd/users-groups-install.sh" "$wd/users-groups-deinstall.sh"; do
            [ -s "$u" ] || continue
            if grep -q -F "$marker" "$u"; then echo "has ${u##*/}"; continue; fi
            if insert "$u" hash "$(where "$u")" "$ports_line"; then echo "added hash ${u##*/}"; else echo "failed ${u##*/}"; fi
        done
    fi
}

check() {
    root="$1"; pfx="$2"; bad=0
    {
        [ -d "$root$pfx/etc" ] && (cd "$root$pfx" && find etc \( -type f -o -type l \))
        [ -d "$root/etc" ] && (cd "$root" && find etc \( -type f -o -type l \) | sed 's,^,/,')
        (cd "$root$pfx" 2> /dev/null && find . -name '*.sample' \( -type f -o -type l \) | sed 's,^\./,,')
    } | sort -u > "${TMPDIR:-/tmp}/azbsd-copyright.$$"
    while IFS= read -r r; do
        case "$r" in /*) f="$root$r" ;; *) f="$root$pfx/$r" ;; esac
        w="$(skipwhy "$f")"
        [ -n "$w" ] && { echo "skip $w $r"; continue; }
        if grep -q -F "$marker" "$f"; then echo "ok $r"; continue; fi
        s="$(syntax "$f" "$r")"
        case "$s" in
            none) echo "skip no-comments $r" ;;
            unknown) echo "unknown $r"; bad=1 ;;
            *) echo "missing $s $r"; bad=1 ;;
        esac
    done < "${TMPDIR:-/tmp}/azbsd-copyright.$$"
    rm -f "${TMPDIR:-/tmp}/azbsd-copyright.$$"
    return "$bad"
}

case "${1:-}" in
    stage) shift; [ $# -ge 4 ] || { echo "usage: $0 stage <stage dir> <prefix> <plist> <program> [<work dir>]" >&2; exit 2; }; stage "$@" ;;
    check) shift; [ $# -eq 2 ] || { echo "usage: $0 check <root> <prefix>" >&2; exit 2; }; check "$@" ;;
    *) echo "usage: $0 stage|check ..." >&2; exit 2 ;;
esac
