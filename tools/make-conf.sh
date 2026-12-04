#!/bin/sh
# make-conf.sh - the parts of tools/make.conf.in, the make.conf of aZBSD and of the builds
# of this tree: 1 the world, the kernel and the ports; 2 the world and the kernel only;
# 3 the ports only; then the paths of tools/build.sh (each from its line "# == ...").
#
# Usage:
#   sh tools/make-conf.sh conf <level> [<template>]
#     the make.conf of a server or of the world of a level (x86-64-v2, x86-64-v3...):
#     a line on where it comes from, then parts 1, 2 and 3 as they are, CPUTYPE of the level
#   sh tools/make-conf.sh part <1|2|3|paths> [<level>] [<template>]
#     what make reads of a part: its lines without the comments and the empty lines (a
#     change of a comment builds nothing again), with CPUTYPE of the level when one is
#     given; the text of the hashes: the stamp .az-world of the world of a level
#     (build-jail.yml) has those of parts 1 and 2, the base of the azsupport_hash of every
#     port (tools/build.sh) parts 1 and 3 and the paths, and of the world the hash of part 1
#   sh tools/make-conf.sh check [<template>]
#     the four lines "# == ..." once each and in their order, nothing but comments and
#     empty lines before part 1, parts 2 and 3 each one block .if ${AZBSD_BUILD:U} == ...
#     ... .endif
# <template>: default tools/make.conf.in of this tree.
# Exit status: 0 done, 1 check failed, 2 usage.

set -eu

top="$(cd "$(dirname "$0")/.." && pwd)"
die() { echo "make-conf: $*" >&2; exit 2; }
usage() { die "usage: sh tools/make-conf.sh conf <level> [<template>] | part <1|2|3|paths> [<level>] [<template>] | check [<template>]"; }
level_ok() { case "$1" in x86-64-v[0-9]) return 0 ;; esac; return 1; }

# region <head|1|2|3|paths>: the lines of a region of the template, its line "# == ..." not
# among them
region() {
    awk -v want="$1" '
        /^# == 1\. / { r = "1"; next }
        /^# == 2\. / { r = "2"; next }
        /^# == 3\. / { r = "3"; next }
        /^# == The paths of tools\/build\.sh ==/ { r = "paths"; next }
        { if ((r == "" ? "head" : r) == want) print }
    ' "$tpl"
}
# meaning: the lines make reads (the comments and the empty lines dropped)
meaning() { sed -e 's/[[:space:]]*#.*//' -e '/^[[:space:]]*$/d'; }
# check_tpl: 0 when the template is made as the usage says, else 1 with the reason
check_tpl() {
    awk '
        function bad(m) { print "make-conf: " FILENAME ":" NR ": " m > "/dev/stderr"; err = 1 }
        /^# == 1\. / { n++; if (seen != "") bad("the line of part 1 not first"); seen = seen "1"; r = 1; next }
        /^# == 2\. / { n++; if (seen != "1") bad("the line of part 2 not after part 1"); seen = seen "2"; r = 2; first = 1; next }
        /^# == 3\. / { n++; if (seen != "12") bad("the line of part 3 not after part 2"); seen = seen "3"; r = 3; first = 1; next }
        /^# == The paths of tools\/build\.sh ==/ { n++; if (seen != "123") bad("the line of the paths not after part 3"); seen = seen "p"; r = 4; next }
        r == 0 && !/^#/ && !/^[[:space:]]*$/ { bad("a line other than a comment before part 1") }
        (r == 2 || r == 3) && !/^#/ && !/^[[:space:]]*$/ {
            if (first) {
                w = (r == 2 ? "world" : "ports")
                if ($0 != ".if ${AZBSD_BUILD:U} == \"" w "\"") bad("part " r " does not begin with .if ${AZBSD_BUILD:U} == \"" w "\"")
                first = 0; depth = 0
            }
            if ($0 ~ /^\.[[:space:]]*if/) depth++
            if ($0 ~ /^\.[[:space:]]*endif/) { depth--; if (depth == 0) closed[r] = NR }
            if (depth <= 0 && closed[r] != NR) bad("part " r ": a line after the .endif of its block")
        }
        END {
            if (seen != "123p") { print "make-conf: " FILENAME ": the lines \"# == ...\" are " (seen == "" ? "none" : seen) ", not 1 2 3 and the paths" > "/dev/stderr"; err = 1 }
            if (!closed[2] || !closed[3]) { print "make-conf: " FILENAME ": the block of part 2 or 3 not closed" > "/dev/stderr"; err = 1 }
            exit err
        }
    ' "$tpl"
}

cmd="${1:-}"
[ $# -gt 0 ] && shift
case "$cmd" in
conf)
    [ $# -ge 1 ] && [ $# -le 2 ] || usage
    level="$1"; level_ok "$level" || die "not a level: $level"
    tpl="${2:-$top/tools/make.conf.in}"
    [ -f "$tpl" ] || die "no $tpl"
    check_tpl || exit 1
    echo "# /etc/make.conf of aZBSD, $level: parts 1, 2 and 3 of tools/make.conf.in of azsupport/ports (tools/make-conf.sh conf $level)"
    echo
    awk '/^# == The paths of tools\/build\.sh ==/ { exit } r { print } /^# == 1\. / { r = 1; print }' "$tpl" |
        sed "s|@CPUTYPE@|$level|" | awk '{ l[NR] = $0 } END { n = NR; while (n > 0 && l[n] == "") n--; for (i = 1; i <= n; i++) print l[i] }'
    ;;
part)
    [ $# -ge 1 ] && [ $# -le 3 ] || usage
    p="$1"; shift
    case "$p" in 1|2|3|paths) ;; *) usage ;; esac
    level=""
    if [ $# -ge 1 ] && level_ok "$1"; then level="$1"; shift; fi
    [ $# -le 1 ] || usage
    tpl="${1:-$top/tools/make.conf.in}"
    [ -f "$tpl" ] || die "no $tpl"
    check_tpl || exit 1
    if [ -n "$level" ]; then region "$p" | meaning | sed "s|@CPUTYPE@|$level|"; else region "$p" | meaning; fi
    ;;
check)
    [ $# -le 1 ] || usage
    tpl="${1:-$top/tools/make.conf.in}"
    [ -f "$tpl" ] || die "no $tpl"
    check_tpl || exit 1
    echo "make-conf: $tpl: parts 1, 2 and 3 and the paths, as they should be"
    ;;
*)
    usage
    ;;
esac
