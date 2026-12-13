#!/bin/sh
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)
#
# tools/cflags-check.sh <package> <log> <flag>...: the flags of the lines of the C and C++
# compilers in the log of the build of a port, against the flags every port gets from the
# make.conf of the run (tools/make.conf.in) and its features: -O3, -march=<CPUTYPE>,
# -fno-strict-aliasing, -fno-delete-null-pointer-checks, -fstack-protector-strong and
# -fstack-clash-protection (SSP_CFLAGS, the feature SSP), -D_FORTIFY_SOURCE=2 (WITH_FORTIFY).
# A build system that puts its own flag after them wins on the line of the compiler (the -O2
# of CMAKE_C_FLAGS_RELEASE of yajl over our -O3, azsupport/ports 3ca8393b), and one that drops
# CFLAGS builds without them; nothing else sees it: tests/ports/hardening-test.sh of the
# publications sees in the ELF files PIE, RELRO and BIND_NOW, a lost SSP only as a note, and
# not the level, the CPU, FORTIFY or the other flags. aZ 08.12.2026 11:07, on a check of every
# port by the lines of the compiler in its log: «делай так окей»; 11:18: «а другое флаги
# сборки? защиты всякие проверяются ли добавлены? и новым портам дается?».
#
# For each <flag> its family on a line decides by its last member: -O<x> (-O alone is -O1,
# a line with none is -O0), -march=<x>, -f[no-]<x>, -D<x>[=<v>] and -U<x>, and
# -fstack-protector[-strong|-all] with -fno-stack-protector. Stronger counts as given:
# -fstack-protector-all for -strong, a higher -D_FORTIFY_SOURCE=<n>.
# The compilers of the lines (the name of the word, gcc16, clang23, cc...) say which compiler
# built the port, which the .comment of its files cannot when the stripping took it away (the
# programs and the library of devel/yajl, 08.12.2026).
# A line of a compiler: a word cc, c++, clang<N>, clang++<N>, gcc<N>, g++<N> (with or without
# a path, after a prefix such as "[12/40]" of ninja or "libtool: compile:"), with -c and a
# source of C or C++ (.c .cc .cpp .cxx .C .m .mm); the lines of configure (conftest) do not
# count. One line on the standard output:
#   OK <package>: <n> compiler lines, all with <flags>; compilers: <name> x<k>, ...
#   WARN <package>: <n> compiler lines; <flag>: <m> lines with <what> x<k> (<files>), ...; ...; compilers: ...
#   UNCHECKED <package>: no compiler lines in the log (a quiet build, or no C and C++)
# tools/build.sh runs it on the log of each port it builds (results/cflags-check.txt and a
# note in the line of the port in summary.txt); it reports, the build goes on.
#
# Usage: sh tools/cflags-check.sh <package> <log> <flag>...   exit 0, 2 without the log
#        sh tools/cflags-check.sh --test                     its cases ("ok" or "FAIL" a line)

check() {
    _pn="$1"
    _log="$2"
    shift 2
    awk -v pn="$_pn" -v want="$*" -v q="'" '
    function base(w) { sub(/.*\//, "", w); return w }
    # the family of a flag: a key, the same for every member
    function fam(x,   k) {
        if (x ~ /^-O/) return "O"
        if (x ~ /^-march=/) return "march"
        if (x ~ /^-f(no-)?stack-protector(-strong|-all)?$/) return "ssp"
        if (x ~ /^-fno-/) { k = x; sub(/^-fno-/, "", k); return "f:" k }
        if (x ~ /^-f/) { k = x; sub(/^-f/, "", k); return "f:" k }
        if (x ~ /^-[DU]/) { k = substr(x, 3); sub(/=.*/, "", k); return "d:" k }
        return ""
    }
    # does the last member <got> of a family give <w>
    function gives(w, got,   a, b) {
        if (got == w) return 1
        if (w == "-fstack-protector-strong" && got == "-fstack-protector-all") return 1
        if (w ~ /^-D[^=]*=[0-9]+$/ && got ~ /^-D[^=]*=[0-9]+$/) {
            a = w; sub(/.*=/, "", a); b = got; sub(/.*=/, "", b)
            return (substr(w, 1, index(w, "=")) == substr(got, 1, index(got, "=")) && b + 0 >= a + 0)
        }
        return 0
    }
    BEGIN {
        nw = split(want, W, / +/)
        for (j = 1; j <= nw; j++) WF[j] = fam(W[j])
    }
    {
        if ($0 ~ /conftest/) next
        n = split($0, w, /[ \t]+/)
        cc = 0; c = 0; src = ""
        split("", last)
        for (i = 1; i <= n; i++) {
            x = w[i]
            gsub("^[(\"" q "]+", "", x)
            gsub("[)\"" q ";,]+$", "", x)
            if (!cc) {
                if (base(x) ~ /^(cc|c[+][+]|clang|clang[+][+]|clang[0-9]+|clang[+][+][0-9]+|clang-[0-9]+|clang[+][+]-[0-9]+|gcc|g[+][+]|gcc[0-9]+|g[+][+][0-9]+)$/) {
                    cc = 1
                    ccname = base(x)
                }
                continue
            }
            if (x == "-c") { c = 1; continue }
            f = fam(x)
            if (f != "") { last[f] = x; continue }
            if (x !~ /^-/ && x ~ /\.(c|cc|cpp|cxx|C|m|mm)$/) src = x
        }
        if (!cc || !c || src == "") next
        total++
        if (!(ccname in ncc)) occ[++nocc] = ccname
        ncc[ccname]++
        for (j = 1; j <= nw; j++) {
            got = (WF[j] in last) ? last[WF[j]] : ""
            if (got == "" && WF[j] == "O") got = "-O0"
            if (gives(W[j], got)) continue
            if (got == "") got = "none"
            k = j SUBSEP got
            if (!(k in bad)) { order[++no] = k }
            bad[k]++
            # up to three files of the lines, each once (libtool compiles a file twice)
            b = base(src)
            if (!((k SUBSEP b) in seen)) {
                seen[k SUBSEP b] = 1
                nex[k]++
                if (nex[k] <= 3) ex[k] = ex[k] (nex[k] > 1 ? ", " : "") b
            }
            badf[j]++
        }
    }
    END {
        if (!total) { printf "UNCHECKED %s: no compiler lines in the log (a quiet build, or no C and C++)\n", pn; exit }
        s = ""
        for (j = 1; j <= nw; j++) {
            if (!badf[j]) continue
            t = ""
            for (m = 1; m <= no; m++) {
                split(order[m], kk, SUBSEP)
                if (kk[1] != j) continue
                t = t (t != "" ? ", " : "") kk[2] " x" bad[order[m]] " (" ex[order[m]] (nex[order[m]] > 3 ? ", ..." : "") ")"
            }
            s = s "; " W[j] ": " badf[j] " lines with " t
        }
        cs = ""
        for (m = 1; m <= nocc; m++) cs = cs (cs != "" ? ", " : "") occ[m] " x" ncc[occ[m]]
        if (s == "") { printf "OK %s: %d compiler lines, all with %s; compilers: %s\n", pn, total, want, cs; exit }
        printf "WARN %s: %d compiler lines%s; compilers: %s\n", pn, total, s, cs
    }' "$_log"
}

if [ "${1:-}" = --test ]; then
    t="$(mktemp -d "${TMPDIR:-/tmp}/cflags-check-test.XXXXXX")" || exit 2
    bad=0
    F="-O3 -march=x86-64-v3 -fno-strict-aliasing -fno-delete-null-pointer-checks -fstack-protector-strong -fstack-clash-protection -D_FORTIFY_SOURCE=2"
    A="-O3 -pipe -fno-strict-aliasing -fno-delete-null-pointer-checks -march=x86-64-v3 -D_FORTIFY_SOURCE=2 -fstack-protector-strong -fstack-clash-protection"
    # case_ <name> <the expected start of the line> <lines of the log>
    case_() {
        printf '%s\n' "$3" > "$t/log"
        # shellcheck disable=SC2086
        _out="$(check p-1 "$t/log" $F)"
        case "$_out" in
            "$2"*) echo "ok   $1: $_out" ;;
            *) echo "FAIL $1: $_out (wanted: $2...)"; bad=$((bad + 1)) ;;
        esac
    }
    case_ ninja-all "OK p-1: 2 compiler lines, all with -O3 -march=x86-64-v3" "[1/3] /usr/local/bin/clang23 $A -c ../src/a.c -o a.o
[2/3] /usr/local/bin/clang23 $A -fPIC -c ../src/b.c -o b.o
[3/3] : && /usr/local/bin/clang23 -O3 -shared -o liba.so a.o b.o"
    case_ cmake-release-o2 "WARN p-1: 2 compiler lines; -O3: 2 lines with -O2 x2 (a.c, b.c); compilers: clang23 x2" "[1/2] /usr/local/bin/clang23 $A -Wall -DNDEBUG -O2 -Wuninitialized -c /w/yajl/src/a.c -o a.o
[2/2] /usr/local/bin/clang23 $A -Wall -DNDEBUG -O2 -Wuninitialized -c /w/yajl/src/b.c -o b.o"
    case_ libtool-gcc "OK p-1: 1 compiler lines, all with $F; compilers: gcc16 x1" "libtool: compile:  gcc16 -DHAVE_CONFIG_H -I. $A -c foo.c  -fPIC -DPIC -o .libs/foo.o"
    case_ no-flags "WARN p-1: 1 compiler lines; -O3: 1 lines with -O0 x1 (x.cc); -march=x86-64-v3: 1 lines with none x1 (x.cc)" "c++ -std=c++17 -c x.cc -o x.o"
    case_ quiet "UNCHECKED p-1: no compiler lines in the log" "  CC       foo.lo
  CCLD     libfoo.la"
    case_ conftest "UNCHECKED p-1: no compiler lines in the log" "configure:4242: cc -c -O0 conftest.c >&5"
    case_ link-only "UNCHECKED p-1: no compiler lines in the log" "cc -O3 -o prog a.o b.o -lm"
    case_ subshell "OK p-1: 1 compiler lines" "(cd src && cc -O2 $A -c 'main.c' -o main.o)"
    case_ o-bare "WARN p-1: 1 compiler lines; -O3: 1 lines with -O x1 (m.c)" "gcc $A -O -c m.c"
    case_ not-a-compiler "UNCHECKED p-1: no compiler lines in the log" "ccache-stats -c foo.c -O2
echo cc1 -O2 -c a.c"
    case_ march-native "WARN p-1: 1 compiler lines; -march=x86-64-v3: 1 lines with -march=native x1 (v.c)" "clang23 $A -march=native -c v.c"
    case_ ssp-off "WARN p-1: 1 compiler lines; -fstack-protector-strong: 1 lines with -fno-stack-protector x1 (s.c)" "clang23 $A -fno-stack-protector -c s.c"
    case_ ssp-all "OK p-1: 1 compiler lines" "clang23 $A -fstack-protector-all -c s.c"
    case_ fortify-undone "WARN p-1: 1 compiler lines; -D_FORTIFY_SOURCE=2: 1 lines with -U_FORTIFY_SOURCE x1 (f.c)" "clang23 $A -U_FORTIFY_SOURCE -c f.c"
    case_ fortify-3 "OK p-1: 1 compiler lines" "clang23 $A -D_FORTIFY_SOURCE=3 -c f.c"
    case_ fortify-1 "WARN p-1: 1 compiler lines; -D_FORTIFY_SOURCE=2: 1 lines with -D_FORTIFY_SOURCE=1 x1 (f.c)" "clang23 $A -D_FORTIFY_SOURCE=1 -c f.c"
    case_ strict-aliasing "WARN p-1: 1 compiler lines; -fno-strict-aliasing: 1 lines with -fstrict-aliasing x1 (a.c)" "clang23 $A -fstrict-aliasing -c a.c"
    case_ jitter-o0 "WARN p-1: 4 compiler lines; -O3: 2 lines with -O0 x2 (rndjent.c)" "libtool: compile: clang23 $A -c a.c
libtool: compile: clang23 $A -O0 -c rndjent.c -fPIC -DPIC -o .libs/rndjent.o
libtool: compile: clang23 $A -O0 -c rndjent.c -o rndjent.o
libtool: compile: clang23 $A -c b.c"
    echo "$bad failed"
    [ "$bad" = 0 ]
    exit
fi

[ $# -ge 3 ] || { echo "usage: sh tools/cflags-check.sh <package> <log> <flag>... | --test" >&2; exit 2; }
[ -f "$2" ] || { echo "UNCHECKED $1: no log $2"; exit 2; }
check "$@"
exit 0
