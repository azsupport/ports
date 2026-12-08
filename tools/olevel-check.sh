#!/bin/sh
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause)
#
# tools/olevel-check.sh <level> <package> <log>: the -O of the lines of the C and C++
# compilers in the log of the build of a port, against <level>, the -O of CFLAGS of the
# make.conf of the run (-O3, tools/make.conf.in). Our packages are built with -O3; a build
# system that puts its own -O after CFLAGS wins on the line of the compiler (the -O2 of
# CMAKE_C_FLAGS_RELEASE of yajl over our -O3, azsupport/ports 3ca8393b), and so does a line
# with no -O at all (the compiler then takes -O0). The last -O of a line decides; aZ
# 08.12.2026 11:07, on a check of every port by the lines of the compiler in its log: «делай
# так окей».
#
# A line of a compiler: a word cc, c++, clang<N>, clang++<N>, gcc<N>, g++<N> (with or
# without a path, after a prefix such as "[12/40]" of ninja or "libtool: compile:"), with -c
# and a source of C or C++ (.c .cc .cpp .cxx .C .m .mm); the lines of configure (conftest)
# do not count. One line on the standard output:
#   OK <package>: <n> compiler lines, all <level>
#   WARN <package>: <m> of <n> compiler lines end with another -O than <level>: <-O> x<k> (<files>), ...
#   UNCHECKED <package>: no compiler lines in the log (a quiet build, or no C and C++)
# tools/build.sh runs it on the log of each port it builds (results/olevel-check.txt and a
# note in the line of the port in summary.txt); it reports, the build goes on.
#
# Usage: sh tools/olevel-check.sh <level> <package> <log>   exit 0, 2 without the log
#        sh tools/olevel-check.sh --test                   its cases ("ok" or "FAIL" a line)

check() {
    awk -v lv="$1" -v pn="$2" -v q="'" '
    function base(w) { sub(/.*\//, "", w); return w }
    {
        if ($0 ~ /conftest/) next
        n = split($0, w, /[ \t]+/)
        cc = 0; c = 0; src = ""; last = ""
        for (i = 1; i <= n; i++) {
            x = w[i]
            gsub("^[(\"" q "]+", "", x)
            gsub("[)\"" q ";,]+$", "", x)
            if (!cc) {
                if (base(x) ~ /^(cc|c[+][+]|clang|clang[+][+]|clang[0-9]+|clang[+][+][0-9]+|clang-[0-9]+|clang[+][+]-[0-9]+|gcc|g[+][+]|gcc[0-9]+|g[+][+][0-9]+)$/)
                    cc = 1
                continue
            }
            if (x == "-c")
                c = 1
            else if (x ~ /^-O([0-9]|s|z|g|fast)?$/)
                last = x
            else if (x !~ /^-/ && x ~ /\.(c|cc|cpp|cxx|C|m|mm)$/)
                src = x
        }
        if (!cc || !c || src == "") next
        total++
        if (last == "") last = "no -O"
        if (last == lv) { good++; next }
        bad[last]++
        if (bad[last] <= 3) ex[last] = ex[last] (bad[last] > 1 ? ", " : "") base(src)
    }
    END {
        if (!total) { printf "UNCHECKED %s: no compiler lines in the log (a quiet build, or no C and C++)\n", pn; exit }
        if (good == total) { printf "OK %s: %d compiler lines, all %s\n", pn, total, lv; exit }
        s = ""
        for (k in bad) s = s (s != "" ? ", " : "") k " x" bad[k] " (" ex[k] (bad[k] > 3 ? ", ..." : "") ")"
        printf "WARN %s: %d of %d compiler lines end with another -O than %s: %s\n", pn, total - good, total, lv, s
    }' "$3"
}

if [ "${1:-}" = --test ]; then
    t="$(mktemp -d "${TMPDIR:-/tmp}/olevel-check-test.XXXXXX")" || exit 2
    bad=0
    # case <name> <expected first word and the rest> <lines of the log>
    case_() {
        printf '%s\n' "$3" > "$t/log"
        _out="$(check -O3 p-1 "$t/log")"
        case "$_out" in
            "$2"*) echo "ok   $1: $_out" ;;
            *) echo "FAIL $1: $_out (wanted: $2...)"; bad=$((bad + 1)) ;;
        esac
    }
    case_ ninja-o3 "OK p-1: 2 compiler lines, all -O3" "[1/3] /usr/local/bin/clang23 -DNDEBUG -O3 -pipe -march=x86-64-v3 -c ../src/a.c -o a.o
[2/3] /usr/local/bin/clang23 -O3 -pipe -fPIC -c ../src/b.c -o b.o
[3/3] : && /usr/local/bin/clang23 -O3 -shared -o liba.so a.o b.o"
    case_ cmake-release-o2 "WARN p-1: 2 of 2 compiler lines end with another -O than -O3: -O2 x2 (a.c, b.c)" "[1/2] /usr/local/bin/clang23 -O3 -pipe -Wall -DNDEBUG -O2 -Wuninitialized -c /w/yajl/src/a.c -o a.o
[2/2] /usr/local/bin/clang23 -O3 -pipe -Wall -DNDEBUG -O2 -Wuninitialized -c /w/yajl/src/b.c -o b.o"
    case_ libtool-gcc "OK p-1: 1 compiler lines, all -O3" "libtool: compile:  gcc16 -DHAVE_CONFIG_H -I. -O3 -pipe -c foo.c  -fPIC -DPIC -o .libs/foo.o"
    case_ no-o "WARN p-1: 1 of 2 compiler lines end with another -O than -O3: no -O x1 (x.cc)" "c++ -std=c++17 -c x.cc -o x.o
c++ -O3 -c y.cpp -o y.o"
    case_ quiet "UNCHECKED p-1: no compiler lines in the log" "  CC       foo.lo
  CCLD     libfoo.la"
    case_ conftest "UNCHECKED p-1: no compiler lines in the log" "configure:4242: cc -c -O0 conftest.c >&5"
    case_ link-only "UNCHECKED p-1: no compiler lines in the log" "cc -O3 -o prog a.o b.o -lm"
    case_ subshell "OK p-1: 1 compiler lines, all -O3" "(cd src && cc -O2 -O3 -c 'main.c' -o main.o)"
    case_ o-bare "WARN p-1: 1 of 1 compiler lines end with another -O than -O3: -O x1 (m.c)" "gcc -O3 -O -c m.c"
    case_ not-a-compiler "UNCHECKED p-1: no compiler lines in the log" "ccache-stats -c foo.c -O2
echo cc1 -O2 -c a.c"
    echo "$bad failed"
    [ "$bad" = 0 ]
    exit
fi

[ $# -eq 3 ] || { echo "usage: sh tools/olevel-check.sh <level> <package> <log> | --test" >&2; exit 2; }
[ -f "$3" ] || { echo "UNCHECKED $2: no log $3"; exit 2; }
check "$1" "$2" "$3"
exit 0
