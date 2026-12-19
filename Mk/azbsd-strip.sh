#!/bin/sh
# azbsd-strip.sh - the programs and shared libraries of a stage without symbols or debug
# sections (aZ, 13.12.2026 10:33: a port that installs its files by its own make install,
# without INSTALL_PROGRAM, INSTALL_LIB or a strip of its own, came out not stripped, and
# only the debug check of tools/build.sh caught it). Every regular file of the stage that
# file(1) says is an ELF executable, pie executable or shared object of x86-64 with a
# symbol table or debug information ("not stripped", "with debug_info") is stripped by
# strip(1), the STRIP_CMD of the framework, as install -s does: no .symtab, no .debug_*,
# the dynamic symbols stay. Not the objects (*.o, *.a, the kernel modules: relocatable,
# their symbols are needed), not an ELF of another machine (a firmware, a boot loader),
# not a link, and not the files AZBSD_STRIP_SKIP of the port names (patterns of sh,
# relative to the stage: a program that checks its own bytes). The mode of a file (setuid,
# setgid) stays what it was. The report, a line a file stripped or skipped, on stdout:
#   stripped <path> <size before> <size after>
#   skipped <path> (AZBSD_STRIP_SKIP)
#   failed <path> <why>
# Usage: sh azbsd-strip.sh <stagedir>   (environment: AZBSD_STRIP_SKIP, STRIP_CMD)
# Exit status: 0, or 1 when a strip failed.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
set -u -f
stage="${1:?usage: sh azbsd-strip.sh <stagedir>}"
strip="${STRIP_CMD:-/usr/bin/strip}"
skip="${AZBSD_STRIP_SKIP:-}"
[ -d "$stage" ] || { echo "failed $stage not a directory"; exit 1; }
rc=0
l="$(mktemp "${TMPDIR:-/tmp}/azbsd-strip.XXXXXX")" || { echo "failed $stage no temporary file"; exit 1; }
# candidates: executable files and the names of shared libraries and modules; file(1)
# decides
find "$stage" -type f \( -perm -u+x -o -perm -g+x -o -perm -o+x -o -name '*.so' -o \
    -name '*.so.*' -o -name '*.node' \) -print | sort > "$l"
while IFS= read -r f; do
    t="$(file -b "$f" 2> /dev/null)"
    # file(1) begins with "setuid ", "setgid " or "sticky " for such a file (sudo, postdrop)
    while :; do
        case "$t" in "setuid "*|"setgid "*|"sticky "*) t="${t#* }" ;; *) break ;; esac
    done
    case "$t" in
        "ELF 64-bit LSB executable, x86-64"*|"ELF 64-bit LSB pie executable, x86-64"*|\
        "ELF 64-bit LSB shared object, x86-64"*) ;;
        *) continue ;;
    esac
    case "$t" in *"not stripped"*|*"with debug_info"*) ;; *) continue ;; esac
    r="${f#"$stage"}"
    s=""
    for p in $skip; do
        # shellcheck disable=SC2254
        case "${r#/}" in $p) s=1; break ;; esac
    done
    if [ -n "$s" ]; then echo "skipped $r (AZBSD_STRIP_SKIP)"; continue; fi
    m="$(stat -f '%Mp%Lp' "$f" 2> /dev/null)" || m=""
    b="$(stat -f '%z' "$f" 2> /dev/null)"
    [ -w "$f" ] || chmod u+w "$f"
    if e="$("$strip" "$f" 2>&1)"; then
        [ -z "$m" ] || chmod "$m" "$f"
        echo "stripped $r $b $(stat -f '%z' "$f" 2> /dev/null)"
    else
        [ -z "$m" ] || chmod "$m" "$f"
        echo "failed $r $(printf '%s' "$e" | tr '\n' ' ' | cut -c1-200)"
        rc=1
    fi
done < "$l"
rm -f "$l"
exit "$rc"
