#!/bin/sh
# SPDX-License-Identifier: BSD-2-Clause
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
# tools/prog-bench.sh <group> [<rounds>]: the speed of programs of this tree built by
# the base clang (clang19, as our ports built them until 26.11.2026), by clang 23
# (clang23, as Mk/bsd.overlay.mk builds them since: devel/llvm23) and by our GCC 16
# (gcc16, lang/gcc16 of this tree, as USES=azgcc builds the PHP of this tree), from the
# same sources with the same flags (aZ, 17.11.2026: which programs besides PHP are faster
# with GCC; 26.11.2026 20:49: «сделай замер всего для нашего гцц 16.2, для базового цланг
# и нашего цланг 23 … Все дерево портов наше проверь»). PB_VARIANTS: the variants (default
# "clang19 clang23 gcc16"; the first is the base of the comparison). The workflow
# .github/workflows/prog-bench.yml runs it in a FreeBSD VM, a job per group.
#
# tools/prog-bench.sh <group> build <variant>: only the builds of the group by one
# variant, packed into results/prebuilt/<group>-<variant>.tar (zstd) for a later run of
# tools/prog-bench.sh <group> <rounds>, which unpacks them in the place of its builds:
# the programs whose three builds do not fit into the time of one VM (node24: 205
# minutes a build, tools/build-minutes.conf) are built in a VM each and measured in one
# (prog-bench.yml, the input split). The measurements of the three are always in one VM:
# two VMs differ more than the compilers do.
#
# The compilers:
#   clang19  cc and c++ of the base system, its ld (lld 19) and ar
#   clang23  clang23, clang++23 and clang-cpp23 of our package llvm23 (the repository
#            azsupport; the official package of the same release until 02.12.2026: ours was
#            not built before 01.12.2026, and the VM went on taking that one), and its ld.lld,
#            llvm-ar, llvm-nm and llvm-ranlib by the names ld, ar, nm and ranlib first in the
#            PATH, as the BINARY_ALIAS of Mk/bsd.overlay.mk
#   gcc16    gcc16 and g++16 of our package gcc16 (the repository azsupport), as
#            Mk/Uses/azgcc.mk: -static-libgcc (and -static-libstdc++ for C++), -std=gnu17
#            for C (GCC 15 and later default to C23), -fno-semantic-interposition (for C++ too:
#            with -fPIC GCC would not inline the exported functions); it assembles and links
#            with the binutils of the ports (USE_BINUTILS of bsd.gcc.mk)
#   <compiler>-nnpc  clang19-nnpc, clang23-nnpc, gcc16-nnpc: that compiler with the flags below
#            and those our builds have since 04.12.2026 after them (PB_NNPC_FLAGS, default
#            -fno-delete-null-pointer-checks -Wformat -Wformat-security, -Werror=format-security
#            until 23a6940; warnings, the same code: the -xfmt variants: tools/make.conf.in
#            and the build scripts of tools/), compared with the variant of the same compiler
#            without them when that runs too, else with the base (aZ, 04.12.2026 23:34, of
#            those flags: «может еще стоит замеры сделать? и сравнить со старыми?»). A build of
#            it that fails is in the report (the lines of format-security of its log too), and
#            the group goes on without that variant
#   <compiler>-x<protection>  clang23-xssp, gcc16-xpie, clang19-xall...: the flags of
#            <compiler>-nnpc (those of our builds since 07.12.2026) less one protection,
#            compared with <compiler>-nnpc when that runs too, else with the base: what each one
#            costs (the A/B of tools/bench-flags-ab.py of azsupport/azsupport). The protections:
#            ssp -fstack-protector-strong, sc -fstack-clash-protection, pie -fPIE -fPIC and -pie,
#            relro -Wl,-zrelro (-Wl,-znorelro in its place: ld.lld makes RELRO unasked), now
#            -Wl,-znow, fort -D_FORTIFY_SOURCE=2 (1 of python), fmt -Wformat
#            -Wformat-security (or -Werror=format-security), all: all of them and
#            -fno-delete-null-pointer-checks. A
#            -xfmt variant whose every program has the code of <compiler>-nnpc (the same
#            instructions: code_sum; warnings change no code) is not measured, said in the
#            report; else it is. A build
#            of a -x variant that fails is as one of a -nnpc variant. The variants of the groups
#            of this file only (those of tools/prog-bench/ name the compilers alone)
# The flags: those of the make.conf of our builds (tools/make.conf.in) for the level
# x86-64-v3, with the protections of Mk/Features it turns on: -O3 -pipe
# -fno-strict-aliasing -march=x86-64-v3, SSP_CFLAGS -fstack-protector-strong
# -fstack-clash-protection, FORTIFY -D_FORTIFY_SOURCE=2, PIE -fPIE -fPIC and -pie, RELRO
# -Wl,-zrelro, BIND_NOW -Wl,-znow (until 26.11.2026 20:49 the flags of the benchmark had
# only -fstack-protector-strong of them). No PGO; no LTO but where the port has it
# (ffmpeg); no debug.
#
# The groups of this file, with the versions of our ports (their files of distinfo;
# SHA-256 checked):
#   compress  zstd 1.5.7 (zstd -b), lz4 1.11.1 (lz4 -b), xxHash 0.8.4 (xxhsum -b),
#             brotli 1.2.1 (brotli -q 5, 9, 11 and -d, timed); on 100 MB of the base
#             system (a tar of /usr/include, /usr/bin and /usr/lib)
#   redis     Redis 8.2.11: redis-server of each, redis-benchmark of the base (-P 16,
#             6000000 requests a test: 2000000 took 1 to 2 seconds, spread 13-70%)
#   postgresql PostgreSQL 18.7: pgbench -S and the TPC-B of pgbench (fsync off), and
#             a query of generate_series (pgbench and psql of the base), against the server
#             of each
#   python    Python 3.12.16 as lang/python312 (libpython3.12.so, LTO, no PIE,
#             _FORTIFY_SOURCE=1): benchmarks of pyperformance (pure Python, --fast)
#   magick    ImageMagick 7.1.2-35, ImageMagick 6.9.13-60, GraphicsMagick 1.3.49
#             (Q16, no OpenMP, no modules): resize, blur, sharpen, rotate and colour
#             operations on a picture of 4000x3000, timed
#   vips      libvips 8.18.7 (one thread): resize, blur, sharpen, rotate, timed
# The other groups are files of tools/prog-bench/ (<group>.sh, or <name>.sh for
# <name><digits>: node.sh for node24 and node18), each with its programs and benchmarks in
# its head; they define g_progs (the programs), g_need (the packages it needs), g_build
# <variant>, g_keep <variant> (the paths of its builds, for the split builds) and
# g_bench, with the functions below.
# Each benchmark <rounds> times (default 5), the variants interleaved (a run of each,
# the first one turning from round to round), the programs on the last CPU (cpuset), a
# load generator on the others; nothing else at the same time. The report:
# results/prog-bench/<group>.md, a table per program (the median of each variant, each
# against the base in %, a -nnpc variant against its compiler without the flags: a minus is
# faster, for times and for rates alike; the spread of each), the ELF facts of the builds
# (PIE, RELRO, BIND_NOW, the imports of SSP and of FORTIFY, the size of .text, the hash of its code),
# and the raw values. A build that fails is in the report with the end of its log, and the
# others are measured without it (the base failing ends the group; in this file's groups any
# variant but a -nnpc or -x one).

set -u
group="${1:?usage: $0 <group> [<rounds>] | $0 <group> build <variant>}"
mode=bench
rounds="${2:-5}"
bvariant=""
if [ "${2:-}" = build ]; then
    mode=build
    bvariant="${3:?usage: $0 <group> build <variant>}"
    rounds=0
fi
top="$(pwd)"
W="${PB_WORK:-/pb}"
R="$top/results/prog-bench"
P="$top/results/prebuilt"
if [ "$mode" = build ]; then name="$group-build-$bvariant"; else name="$group"; fi
mkdir -p "$W/dist" "$W/src" "$W/ok" "$W/fails" "$W/cfg" "$R" "$P"
raw="$W/raw-$name"
rm -rf "$raw"; mkdir -p "$raw"
out="$R/$name.md"
log="$R/$name.log"
: > "$out"
exec 3>> "$log"
say() { echo "== $(date -u +%H:%M:%S) $*"; echo "== $(date -u +%H:%M:%S) $*" >&3; }
die() { say "FAIL: $*"; echo "FAIL: $*" >> "$out"; exit 1; }
# bfail <what> <log>: a build failed: the end of its log into the report, the end
bfail() {
    { echo; echo "FAIL: $1, the last 40 lines of ${2##*/}:"; echo '```'; tail -n 40 "$2"; echo '```'; } >> "$out"
    tail -n 40 "$2" >&3
    # a build of a -nnpc or -x variant (<what> ends with the variant; the flags of
    # PB_NNPC_FLAGS): the lines of its log of -Werror=format-security (with make -j they are
    # seldom in its end), and the group goes on without that variant
    _bv="${1##* }"
    case "$_bv" in *-nnpc|*-x*)
        case " $variants_all " in *" $_bv "*)
            if [ "$_bv" != "$base" ]; then
                # the diagnostics ([-Werror=format-security] of GCC, [-Werror,-Wformat-security] of
                # clang), not the command lines with the flag
                { echo; echo "the errors of format-security in ${2##*/} ($(grep -c -E '\[-W[^]]*format-security\]' "$2") lines):"; echo '```'
                    grep -n -B 2 -E '\[-W[^]]*format-security\]' "$2" | head -n 36 | cut -c1-400; echo '```'; } >> "$out"
                variants="$(echo " $variants " | sed "s/ $_bv / /" | sed 's/^ *//; s/ *$//')"
                say "FAIL: $1 (${2##*/}): the group goes on without $_bv"
                return 1
            fi ;;
        esac ;;
    esac
    die "$1 (${2##*/})"
}
ncpu="$(sysctl -n hw.ncpu)"
last=$((ncpu - 1))
others="0-$((last - 1))"

F="-O3 -pipe -fno-strict-aliasing -march=x86-64-v3 -fstack-protector-strong -fstack-clash-protection -fPIE -fPIC -D_FORTIFY_SOURCE=2"
LF="-pie -Wl,-zrelro -Wl,-znow"
# the flags of the -nnpc variants, after those of their compiler (the head)
# (-Wformat-security a warning, not -Werror=format-security, since 23a6940: as tools/make.conf.in)
NNPC="${PB_NNPC_FLAGS:--fno-delete-null-pointer-checks -Wformat -Wformat-security}"
if [ "$mode" = build ]; then
    variants_all="$bvariant"
else
    # shellcheck disable=SC2086
    variants_all="$(echo ${PB_VARIANTS:-clang19 clang23 gcc16})"
fi
for _v in $variants_all; do
    case "$_v" in
    clang19|clang23|gcc16|clang19-nnpc|clang23-nnpc|gcc16-nnpc) ;;
    clang19-x*|clang23-x*|gcc16-x*)
        case "${_v#*-x}" in ssp|sc|pie|relro|now|fort|fmt|all) ;;
            *) die "PB_VARIANTS: unknown protection of $_v (ssp sc pie relro now fort fmt all)" ;; esac ;;
    *) die "PB_VARIANTS: unknown variant $_v (clang19 clang23 gcc16, each also as <compiler>-nnpc and <compiler>-x<protection>)" ;;
    esac
done
# the base of the comparison: the first variant
base="${variants_all%% *}"
variants="$variants_all"
# the variants not measured, though built (a -xfmt variant with the code of its -nnpc one)
dropped=""
# the compilers of the variants (a -nnpc or -x variant has that of its name)
compilers="$(for _v in $variants_all; do echo "${_v%%-*}"; done | sort -u | tr '\n' ' ')"
# cmp_of <variant>: the variant it is compared with: a -nnpc variant with its compiler without
# the flags, a -x variant with <compiler>-nnpc, when that runs too; the others with the base
cmp_of() {
    case "$1" in
    *-nnpc)
        case " $variants_all " in *" ${1%-nnpc} "*) echo "${1%-nnpc}"; return 0 ;; esac ;;
    *-x*)
        case " $variants_all " in *" ${1%%-*}-nnpc "*) echo "${1%%-*}-nnpc"; return 0 ;; esac ;;
    esac
    echo "$base"
}
# less_flags <protection> <flags>: the flags without that protection (the head: the -x variants)
less_flags() {
    case "$1" in
    ssp) _le='s/ -fstack-protector-strong / /g' ;;
    sc) _le='s/ -fstack-clash-protection / /g' ;;
    pie) _le='s/ -fPIE / /g; s/ -fPIC / /g; s/ -pie / /g' ;;
    relro) _le='s/ -Wl,-zrelro / -Wl,-znorelro /g' ;;
    now) _le='s/ -Wl,-znow / /g' ;;
    fort) _le='s/ -D_FORTIFY_SOURCE=[0-9] / /g' ;;
    fmt) _le='s/ -Wformat / /g; s/ -Werror=format-security / /g; s/ -Wformat-security / /g' ;;
    all) _le='s/ -fstack-protector-strong / /g; s/ -fstack-clash-protection / /g; s/ -fPIE / /g; s/ -fPIC / /g; s/ -pie / /g; s/ -Wl,-zrelro / -Wl,-znorelro /g; s/ -Wl,-znow / /g; s/ -D_FORTIFY_SOURCE=[0-9] / /g; s/ -Wformat / /g; s/ -Werror=format-security / /g; s/ -Wformat-security / /g; s/ -fno-delete-null-pointer-checks / /g' ;;
    *) die "less_flags: unknown protection $1" ;;
    esac
    # twice: a flag right after the same flag has lost its space before it to the first one
    echo " $2 " | sed -e "$_le" -e "$_le" | sed -e 's/^ *//' -e 's/ *$//'
}
PATH0="$PATH"
LLVM23=/usr/local/llvm23/bin
gcc_bin="$(command -v gcc16 || :)"
gxx_bin="$(command -v g++16 || :)"
case " $compilers " in *" gcc16 "*)
    [ -n "$gcc_bin" ] || die "no gcc16 (pkg install -r azsupport gcc16)"
    [ "$(pkg query %R gcc16 2> /dev/null)" = azsupport ] || die "gcc16 is not of the repository azsupport: $(pkg query '%n-%v of %R' gcc16 2> /dev/null)"
    "$gcc_bin" --version | head -n 1 | grep -q ' 16\.2\.0' || die "gcc16 is not our 16.2.0: $("$gcc_bin" --version | head -n 1)" ;;
esac
case " $compilers " in *" gcc16 "*)
    # -pie for programs only: GCC takes the -pie of LDFLAGS after -shared and links a shared
    # object as a program (lang/python312: "Scrt1.o: undefined reference to `main'"); clang
    # leaves it out with -shared (IsPIE of its FreeBSD.cpp), and the libtool of PHP does not
    # pass it to a shared library: a wrapper of gcc16 and g++16 drops it there
    mkdir -p "$W/bin-gcc16"
    for t in gcc16 g++16; do
        printf '%s\n' '#!/bin/sh' 'case " $* " in *" -shared "*)' '    for a do shift; [ "$a" = -pie ] || set -- "$@" "$a"; done ;;' 'esac' \
            "exec $(command -v "$t") \"\$@\"" > "$W/bin-gcc16/$t"
        chmod 755 "$W/bin-gcc16/$t"
    done
    gcc_bin="$W/bin-gcc16/gcc16" gxx_bin="$W/bin-gcc16/g++16" ;;
esac
case " $compilers " in *" clang23 "*)
    [ -x "$LLVM23/clang" ] || die "no clang23 (pkg install -r azsupport llvm23)"
    # ours, as the ports are built by: not the official package of the same release (the
    # clang 23 of the measurements until 02.12.2026)
    [ "$(pkg query %R llvm23 2> /dev/null)" = azsupport ] || die "llvm23 is not of the repository azsupport: $(pkg query '%n-%v of %R' llvm23 2> /dev/null)"
    # the BINARY_ALIAS of Mk/bsd.overlay.mk
    mkdir -p "$W/bin-clang23"
    for t in cc:clang c++:clang++ cpp:clang-cpp clang:clang clang++:clang++ ar:llvm-ar nm:llvm-nm ranlib:llvm-ranlib ld:ld.lld; do
        ln -sf "$LLVM23/${t#*:}" "$W/bin-clang23/${t%%:*}"
    done ;;
esac
# set_cc <variant>: CC, CXX, CPP, the flags and the PATH of the variant in the environment
set_cc() {
    case "$1" in
    *-nnpc)
        set_cc "${1%-nnpc}"
        export CFLAGS="$CFLAGS $NNPC" CXXFLAGS="$CXXFLAGS $NNPC" ;;
    *-x*)
        set_cc "${1%%-*}-nnpc"
        CFLAGS="$(less_flags "${1#*-x}" "$CFLAGS")" CXXFLAGS="$(less_flags "${1#*-x}" "$CXXFLAGS")"
        LDFLAGS="$(less_flags "${1#*-x}" "$LDFLAGS")"
        export CFLAGS CXXFLAGS LDFLAGS ;;
    clang19)
        unset AR NM RANLIB
        export PATH="$PATH0" CC=cc CXX=c++ CPP=cpp CFLAGS="$F" CXXFLAGS="$F" LDFLAGS="$LF" ;;
    clang23)
        export PATH="$W/bin-clang23:$PATH0" CC=/usr/local/bin/clang23 CXX=/usr/local/bin/clang++23 \
            CPP=/usr/local/bin/clang-cpp23 CFLAGS="$F" CXXFLAGS="$F" LDFLAGS="$LF"
        export AR="$LLVM23/llvm-ar" NM="$LLVM23/llvm-nm" RANLIB="$LLVM23/llvm-ranlib" ;;
    gcc16)
        # the archiver of GCC for the LTO of a build that has it (unbound, ffmpeg)
        export AR=gcc-ar16 NM=gcc-nm16 RANLIB=gcc-ranlib16
        export PATH="$PATH0" CC="$gcc_bin -static-libgcc" CXX="$gxx_bin -static-libgcc -static-libstdc++" CPP=cpp16
        export CFLAGS="$F -std=gnu17 -fno-semantic-interposition"
        export CXXFLAGS="$F -fno-semantic-interposition" LDFLAGS="$LF" ;;
    *) die "unknown variant $1" ;;
    esac
}
# the compilers a file was built with, from its .comment (the C runtime of the base
# system, crt1.o and the like, adds the base clang to every program), and lld (it writes
# "Linker: LLD <version>" there; GNU ld nothing)
cc_of() { readelf -p .comment "$1" 2> /dev/null | grep -o -E '((FreeBSD )?clang version|GCC: \([^)]*\)|Linker: LLD) [0-9.]+' | sort -u | tr '\n' ' '; }
# code_sum <file>: the SHA-256 (16 digits) of its code as objdump disassembles it, without the
# addresses, the numbers (displacements, immediates, targets) and the names of the symbols: the
# same for two builds of the same code whose strings differ (the paths of their builds in
# __FILE__, the prefix of an install), which order the merged strings otherwise and move the
# addresses in .text (47755531718: the .text of libvips of clang23-xfmt and clang23-nnpc); "?"
# when there is no disassembly
code_sum() {
    _od=objdump; [ -x /usr/local/bin/objdump ] && _od=/usr/local/bin/objdump
    "$_od" -d --no-show-raw-insn "$1" 2> /dev/null | awk '
        /^Disassembly of section/ { print; next }
        /^[0-9a-f]+ <[^>]*>:$/ { print "<fn>"; next }
        /^ *[0-9a-f]+:/ {
            l = $0; sub(/^ *[0-9a-f]+:[ \t]*/, "", l); gsub(/<[^>]*>/, "", l)
            n = split(l, t, /[ \t,()]+/); o = ""
            for (i = 1; i <= n; i++) if (t[i] != "" && t[i] !~ /^[*]?[$]?-?(0x)?[0-9a-f]*[0-9][0-9a-f]*$/) o = o " " t[i]
            print o
        }' > "$W/elf/code.txt"
    if [ "$(wc -l < "$W/elf/code.txt")" -gt 10 ]; then sha256 -q "$W/elf/code.txt" | cut -c1-16; else echo "?"; fi
}
# elf_note <program> <variant> <file>: the ELF facts of a build into $W/elf/<group>, a line
# each: its type (DYN with an interpreter: PIE; EXEC: no PIE; DYN without one: a library),
# RELRO (a segment GNU_RELRO), BIND_NOW (DF_BIND_NOW or DF_1_NOW), the imports of SSP
# (__stack_chk_fail) and of FORTIFY (__*_chk), the size of .text and the hash of its code
# (code_sum)
elf_note() {
    [ -f "$3" ] || return 0
    mkdir -p "$W/elf"
    _et="$(readelf -h "$3" 2> /dev/null | sed -n -E 's/^ *Type: *([A-Z]+).*/\1/p' | head -n 1)"
    _eph="$(readelf -l "$3" 2> /dev/null)"
    _ei=no; echo "$_eph" | grep -q -w INTERP && _ei=yes
    _er=no; echo "$_eph" | grep -q -w GNU_RELRO && _er=yes
    _en=no; readelf -d "$3" 2> /dev/null | grep -q -E 'BIND_NOW|[[:space:]]NOW([[:space:]]|$)' && _en=yes
    _eu="$(nm -D -u "$3" 2> /dev/null)"
    _es="$(echo "$_eu" | grep -c -E '(^|[[:space:]])__stack_chk_fail(@|$)')"
    _ef="$(echo "$_eu" | grep -c -E '(^|[[:space:]])__[a-z0-9_]+_chk(@|$)')"
    rm -f "$W/elf/text.bin"
    _tz="?"
    if objcopy -O binary -j .text "$3" "$W/elf/text.bin" 2> /dev/null && [ -s "$W/elf/text.bin" ]; then
        _tz="$(wc -c < "$W/elf/text.bin" | tr -d ' ')"
    fi
    _ts="$(code_sum "$3")"
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "${3#"$W"/}" "${_et:-?}" "$_ei" "$_er" "$_en" \
        "$_es" "$_ef" "$_tz" "$_ts" >> "$W/elf/$group"
}
# fmt_drop: a <compiler>-xfmt variant whose every build has the code of <compiler>-nnpc
# (code_sum) is not measured (the head); what was compared goes into the notes of the report
fmt_drop() {
    for _v in $variants; do
        case "$_v" in *-xfmt) ;; *) continue ;; esac
        _f="${_v%-xfmt}-nnpc"
        _same="" _diff=""
        case " $variants " in *" $_f "*) ;; *)
            echo "$group $_v: not against $_f (not a variant, or its build failed): measured" >> "$W/fails/$group-notes-fmt.md"
            continue ;;
        esac
        if [ -f "$W/elf/$group" ]; then
            while IFS="$(printf '\t')" read -r _p _vv _x1 _x2 _x3 _x4 _x5 _x6 _x7 _x8 _sum; do
                [ "$_vv" = "$_v" ] || continue
                _o="$(awk -F '\t' -v p="$_p" -v v="$_f" '$1 == p && $2 == v { print $11; exit }' "$W/elf/$group")"
                if [ -n "$_o" ] && [ "$_o" = "$_sum" ] && [ "$_sum" != "?" ]; then _same="$_same $_p"; else _diff="$_diff $_p"; fi
            done < "$W/elf/$group"
        fi
        if [ -n "$_same" ] && [ -z "$_diff" ]; then
            variants="$(echo " $variants " | sed "s/ $_v / /" | sed 's/^ *//; s/ *$//')"
            dropped="$dropped $_v"
            echo "$group $_v: the code of$_same is that of $_f, instruction for instruction (code_sum: -Wformat -Werror=format-security change no code): built, not measured" >> "$W/fails/$group-notes-fmt.md"
        else
            echo "$group $_v: the code of${_diff:- none of its builds} is not that of $_f${_same:+ (the same:$_same)}: measured" >> "$W/fails/$group-notes-fmt.md"
        fi
        say "$(tail -n 1 "$W/fails/$group-notes-fmt.md")"
    done
}

# need <package>...: packages the group needs: those of the repository azsupport where it
# has them (its priority in the VM, as on a server), else those of FreeBSD; the report
# lists the packages of each
need() {
    env ASSUME_ALWAYS_YES=yes pkg install -y "$@" > "$W/pkg-$name.log" 2>&1 || {
        tail -n 20 "$W/pkg-$name.log" >&3; die "pkg install $*: $(tail -n 3 "$W/pkg-$name.log" | tr '\n' ' ')"; }
}

# fetch_try <file> <sha256> <url>...: into $W/dist, the first URL that gives it with that
# SHA-256; false when none does
fetch_try() {
    f="$W/dist/$1"; sum="$2"; shift 2
    if [ ! -f "$f" ] || [ "$(sha256 -q "$f")" != "$sum" ]; then
        rm -f "$f"
        for u in "$@"; do
            if curl -fsSL --connect-timeout 20 --retry 2 -o "$f.part" "$u" 2>> "$log"; then
                if [ "$(sha256 -q "$f.part")" = "$sum" ]; then mv -f "$f.part" "$f"; break; fi
                echo "$u: SHA-256 $(sha256 -q "$f.part"), not $sum" >> "$log"
            fi
        done
    fi
    [ -f "$f" ]
}
# fetch <file> <sha256> <url>...: as fetch_try, the end when none gives it
fetch() { fetch_try "$@" || die "cannot download $1 with the SHA-256 $2 ($(shift 2; echo "$*"))"; }
# unpack <file> <dir>: the tarball into <dir> (its top directory stripped)
unpack() { rm -rf "$2"; mkdir -p "$2" && tar -xf "$W/dist/$1" -C "$2" --strip-components 1 || die "cannot unpack $1"; }
# cfg_keep <program> <variant> <file>: the defines its configure wrote (config.h, or lines of
# "#define NAME value"), for cfg_diff
cfg_keep() {
    [ -f "$3" ] || return 0
    sed -n -E -e 's/^#define ([A-Za-z0-9_]+)$/\1/p' -e 's/^#define ([A-Za-z0-9_]+)[[:space:]]+(.*)$/\1 \2/p' \
        -e 's/^\/\* #undef ([A-Za-z0-9_]+) \*\/$/\1 (undef)/p' "$3" | sort -u > "$W/cfg/$1-$2"
}
# cfg_diff: a note per program and variant whose configure found otherwise than for the variant
# it is compared with (cmp_of: the base, or for a -nnpc variant its compiler without the flags;
# Python 3.12 sets the flags of LTO for a CC of *clang* or *gcc* alone; bash 5.3 by clang19
# took twice the time of the others in ${s//a/b}, 45918232254): the defines that differ, but
# for those that name the compiler, its flags or the directories of the build; for a -nnpc
# variant also when they do not differ (its -Werror=format-security could fail a test of
# configure)
cfg_diff() {
    for _v in $variants_all; do
        [ "$_v" != "$base" ] || continue
        _b="$(cmp_of "$_v")"
        for _f in "$W/cfg"/*-"$_v"; do
            [ -f "$_f" ] || continue
            _p="${_f##*/}"; _p="${_p%-"$_v"}"
            [ -f "$W/cfg/$_p-$_b" ] || continue
            _d="$(diff "$W/cfg/$_p-$_b" "$_f" | grep -v -E '/pb/|clang|gcc|g\+\+|c\+\+|-O[0-9s]|-march|-std=|"cc[ "]|-W[a-z]|-f[a-z]|-pie|-static' |
                sed -n -E -e "s/^< (.*)/$_b \\1/p" -e "s/^> (.*)/$_v \\1/p" | head -n 40 | tr '\n' ';' | sed -e 's/;$//' -e 's/;/; /g')"
            if [ -n "$_d" ]; then
                echo "$_p $_v: its configure found otherwise than for $_b (its config.h, the compiler and the flags aside): $_d" >> "$W/fails/$group-notes-cfg.md"
            else
                case "$_v" in *-nnpc) echo "$_p $_v: its configure found the same as for $_b ($(wc -l < "$_f" | tr -d ' ') defines of its config.h, the compiler and the flags aside)" >> "$W/fails/$group-notes-cfg.md" ;; esac
            fi
        done
    done
}
# boost_gcc16 <library>...: those libraries of Boost 1.92.0 (devel/boost-libs) by gcc16 into
# $W/boost-gcc16 (include: the headers of its tree; lib: the archives), after set_cc gcc16: the
# C++ libraries of the packages are of clang and libc++, and a program of gcc16 (libstdc++)
# does not link with them (45914480695: Boost.Program_options of gearmand; 45919701720:
# Boost.Filesystem of manticore32). As devel/boost-libs builds them: release, gnu++17 (no
# Cobalt); static here, not PIC (manticore32 is no PIE, as the archives of boost-libs), with
# pic first PIC (gearmand: its configure links PIE, 45926567019); b2 by the base clang. Said in
# the report (the notes of gcc16)
boost_gcc16() {
    _bf="$(echo "$CXXFLAGS" | sed -e 's/ -fPIE//' -e 's/ -fPIC//')"
    if [ "$1" = pic ]; then _bf="$CXXFLAGS"; shift; fi
    fetch boost_1_92_0.tar.bz2 5c1d40cb8e19adbf740a4ec2da35b3e58f3f5804b1dce44deb53df72193cbc6c \
        https://archives.boost.io/release/1.92.0/source/boost_1_92_0.tar.bz2
    _bs="$W/src/boost-gcc16"
    [ -d "$_bs/boost" ] || unpack boost_1_92_0.tar.bz2 "$_bs"
    _bw=""; for _l in "$@"; do _bw="$_bw --with-$_l"; done
    echo "using gcc : 16 : $gxx_bin ;" > "$W/boost-user.jam"
    # shellcheck disable=SC2086
    (cd "$_bs" && { [ -x b2 ] || env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u LDFLAGS -u AR -u NM -u RANLIB PATH="$PATH0" ./bootstrap.sh --with-toolset=clang; } &&
        ./b2 -j"$ncpu" --user-config="$W/boost-user.jam" toolset=gcc-16 variant=release link=static \
            threading=multi runtime-link=shared cxxstd=17 cxxstd-dialect=gnu \
            cxxflags="$_bf" \
            $_bw --stagedir="$W/boost-gcc16" stage) >> "$W/b-boost-gcc16.log" 2>&1 || return 1
    mkdir -p "$W/boost-gcc16/include" && ln -sfh "$_bs/boost" "$W/boost-gcc16/include/boost" || return 1
    for _l in "$@"; do [ -f "$W/boost-gcc16/lib/libboost_$_l.a" ] || return 1; done
    echo "$group gcc16: Boost ($*) 1.92.0 of its own, by gcc16 (static, release, gnu++17, as devel/boost-libs, with $_bf; boost-libs of the packages: $(pkg query %v boost-libs)): the C++ libraries of the packages are of clang and libc++, and a program of gcc16 (libstdc++) does not link with them" >> "$W/fails/$group-notes-gcc16.md"
}

# bok <program> <variant> <file>: the build of the program by the variant is there
bok() { : > "$W/ok/$group-$1-$2"; say "$1 $2: built: $(cc_of "$3")"; }
# have <program> <variant>: it was built
have() { [ -f "$W/ok/$group-$1-$2" ]; }
# bno <program> <variant> <log>: its build failed: the end of its log into the report
# (and into the log of the job); the others go on without it, clang19 (the base of the
# comparison) failing ends the group
bno() {
    { echo; echo "FAIL: the build of $1 by $2, the last 40 lines of ${3##*/} (and its last lines of errors before them):"; echo; echo '```'
        head -n "$(( $(wc -l < "$3") - 40 ))" "$3" 2> /dev/null | grep -n -E '(^|[^a-z])(error|Error|ERROR|\*\*\*|FAIL|Abort|undefined reference|No such file|cannot find|recompile with|bad value)' | tail -n 12
        echo '---'; tail -n 40 "$3"; echo '```'; } >> "$W/fails/$group-$2.md"
    tail -n 40 "$3" >&3
    # and its last lines into the log of the job too (a VM that does not end copies back no report)
    tail -n 12 "$3" | cut -c1-300 | sed 's/^/    /'
    say "FAIL: the build of $1 by $2 (${3##*/})"
}

# record <program> <bench> <unit> <lower|higher> <variant> <value>: a value of a round (a / of
# the name of a benchmark as ∕, the division slash: the name is that of a file)
record() {
    case "$6" in ''|*[!0-9.]*) say "$1 $2 $5: no number ('$6')"; return 0 ;; esac
    _rb="$(printf '%s' "$2" | sed 's|/|∕|g')"
    echo "$6" >> "$raw/$1|$_rb|$3|$4|$5" || say "$1 $2 $5: cannot record $6"
}
median() { sort -n "$1" | awk '{ v[NR] = $1 } END { if (NR == 0) exit; if (NR % 2) print v[(NR + 1) / 2]; else print (v[NR / 2] + v[NR / 2 + 1]) / 2 }'; }
# spread <file>: (max - min) / median of the values, in %
spread() { sort -n "$1" | awk '{ v[NR] = $1 } END { if (NR < 2) { print "-"; exit }
    m = (NR % 2) ? v[(NR + 1) / 2] : (v[NR / 2] + v[NR / 2 + 1]) / 2
    if (m == 0) { print "-"; exit }; printf "%.1f%%\n", (v[NR] - v[1]) / m * 100 }'; }
# timed <variant> <program> <bench> <command>...: the seconds of the command (real);
# a command that fails is said, not recorded
timed() {
    _v="$1" _p="$2" _b="$3"; shift 3
    if /usr/bin/time -p -o "$W/time.out" "$@" > /dev/null 2> "$W/cmd.err"; then
        record "$_p" "$_b" s lower "$_v" "$(awk '$1 == "real" { print $2 }' "$W/time.out")"
    else
        say "$_p $_b $_v: failed: $(tail -n 2 "$W/cmd.err" | tr '\n' ' ' | cut -c1-300)"
    fi
}
# timed5 <variant> <program> <bench> <command>...: as timed, five runs of the command
# in one time (time -p has 10 ms: too coarse for the operations of a fraction of a
# second)
timed5() {
    _v="$1" _p="$2" _b="$3"; shift 3
    if /usr/bin/time -p -o "$W/time.out" sh -c 'for i in 1 2 3 4 5; do "$@" > /dev/null || exit 1; done' sh "$@" 2> "$W/cmd.err"; then
        record "$_p" "$_b" s5 lower "$_v" "$(awk '$1 == "real" { print $2 }' "$W/time.out")"
    else
        say "$_p $_b $_v: failed: $(tail -n 2 "$W/cmd.err" | tr '\n' ' ' | cut -c1-300)"
    fi
}
# timedin <variant> <program> <bench> <input> <command>...: as timed, the file <input> on
# the standard input of the command
timedin() {
    _v="$1" _p="$2" _b="$3" _i="$4"; shift 4
    if /usr/bin/time -p -o "$W/time.out" "$@" < "$_i" > /dev/null 2> "$W/cmd.err"; then
        record "$_p" "$_b" s lower "$_v" "$(awk '$1 == "real" { print $2 }' "$W/time.out")"
    else
        say "$_p $_b $_v: failed: $(tail -n 2 "$W/cmd.err" | tr '\n' ' ' | cut -c1-300)"
    fi
}
# wrkrate <variant> <program> <bench> <url> [<wrk option>...]: the requests per second of
# wrk (3 threads, 64 connections, 8 seconds, a timeout of 10 s) on the other CPUs, against a
# server on the last one; a run with non-2xx/3xx answers or errors of connect, read or
# write is said, not recorded (timeouts are said)
wrkrate() {
    _v="$1" _p="$2" _b="$3" _u="$4"; shift 4
    cpuset -l "$others" wrk -t 3 -c "${PB_WRK_CONN:-64}" -d "${PB_WRK_TIME:-8}s" --timeout 10s "$@" "$_u" > "$W/wrk.out" 2>&1
    if grep -q -E 'Non-2xx or 3xx responses|Socket errors: connect [1-9]|Socket errors: .*(read|write) [1-9]' "$W/wrk.out"; then
        say "$_p $_b $_v: wrk: $(grep -E 'Non-2xx|Socket errors|Requests/sec' "$W/wrk.out" | tr '\n' ' ')"
        return 0
    fi
    grep -q 'Socket errors' "$W/wrk.out" && say "$_p $_b $_v: wrk: $(grep 'Socket errors' "$W/wrk.out")"
    record "$_p" "$_b" rps higher "$_v" "$(awk '$1 == "Requests/sec:" { print $2 }' "$W/wrk.out")"
}
# order <round>: the variants, the first one turning from round to round
order() { if [ $(( $1 % 2 )) = 1 ]; then echo "$variants"; else echo "$variants" | awk '{ for (i = NF; i > 0; i--) printf "%s ", $i }'; fi; }
# waitport <port>: until something listens on 127.0.0.1:<port> (20 s at most)
waitport() {
    _n=0
    while ! sockstat -4 -l -P tcp -p "$1" 2> /dev/null | grep -q ":$1 "; do
        _n=$((_n + 1)); [ "$_n" -le 200 ] || return 1; sleep 0.1
    done
}

# pbrd: a tmpfs of 4 GB on /mnt/pbrd (the files of a benchmark off the disk)
pbrd() { mkdir -p /mnt/pbrd && { mount | grep -q ' /mnt/pbrd ' || mount -t tmpfs -o size=4g tmpfs /mnt/pbrd; }; }

# the report: the compilers, the builds that failed, a table per program of the medians
report() {
    cfg_diff
    _ld19="$(ld --version 2> /dev/null | head -n 1)"
    {
        echo "# prog-bench: $group"
        echo
        echo "FreeBSD $(uname -r), $(sysctl -n hw.model), $ncpu CPUs; rounds $rounds, medians;"
        echo "variants: $variants_all; the base of the comparison: $base$(case " $variants_all " in *-nnpc*) echo "; a <compiler>-nnpc variant against <compiler> when that ran" ;; esac)$(case " $variants_all " in *-x*) echo "; a <compiler>-x<protection> variant (the flags of <compiler>-nnpc less that protection) against <compiler>-nnpc when that ran" ;; esac)${dropped:+; built, not measured:$dropped}."
        echo "flags: $F; LDFLAGS $LF (gcc16: and -std=gnu17 for C, -fno-semantic-interposition, -static-libgcc, -static-libstdc++ for C++; -pie left out of a link with -shared, as clang does)$(case " $variants_all " in *-nnpc*|*-x*) echo "; the -nnpc variants: and $NNPC" ;; esac); a group or a program with flags of its own (as its port) says so"
        echo
        # a line per variant: its compiler, the package and its repository (a -nnpc or -x variant: its flags too)
        for _v in $variants_all; do
            _x=""
            case "$_v" in *-nnpc|*-x*)
                # shellcheck disable=SC2030,SC2031
                _x="; its flags: $(set_cc "$_v"; echo "CFLAGS $CFLAGS; CXXFLAGS $CXXFLAGS; LDFLAGS $LDFLAGS")" ;;
            esac
            case "${_v%%-*}" in
            clang19)
                echo "compiler $_v: $(cc --version | head -n 1) — the cc of the base system (FreeBSD $(uname -r), not a package); its linker: ${_ld19:-?}$_x" ;;
            clang23)
                echo "compiler $_v: $("$LLVM23/clang" --version | head -n 1) — ours: the package $(pkg query %n-%v llvm23 2> /dev/null) of the repository azsupport ($(pkg query %R llvm23 2> /dev/null); the release azsupport-fbsd15-amd64v3 of azsupport/ports), as Mk/bsd.overlay.mk: its ld.lld ($("$LLVM23/ld.lld" --version | head -n 1)), llvm-ar, llvm-nm and llvm-ranlib by the names ld, ar, nm and ranlib$_x" ;;
            gcc16)
                _gld="$("$gcc_bin" -print-prog-name=ld)"
                echo "compiler $_v: $("$gcc_bin" --version | head -n 1) — ours: the package $(pkg query %n-%v gcc16 2> /dev/null) of the repository azsupport ($(pkg query %R gcc16 2> /dev/null); the release azsupport-fbsd15-amd64v3 of azsupport/ports), as Mk/Uses/azgcc.mk; its linker: $_gld ($("$_gld" --version 2> /dev/null | head -n 1))$_x" ;;
            esac
        done
        echo
        echo "packages of the repository azsupport: $(pkg query -a '%R %n-%v' 2> /dev/null | awk '$1 == "azsupport" { printf "%s ", $2 }')"
        echo
        echo "packages of FreeBSD (the repository azsupport has none of that name; those of the base system aside): $(pkg query -a '%R %n-%v' 2> /dev/null | awk '$1 != "azsupport" && $1 != "FreeBSD-base" && $2 !~ /^FreeBSD-/ { printf "%s ", $2 }')"
        echo
        echo "<variant> against <variant>: a minus is faster (for times and for rates); spread <variant>: (max - min) / median of its rounds;"
        echo "units: s (seconds, lower is better), s5 (seconds of five runs), MBps (MB/s), MiBps (MiB/s), rps (requests/s),"
        echo "tps (transactions/s), qps (queries/s), ops (operations/s)."
        if [ -n "$(ls "$W/fails" 2> /dev/null | grep "^$group-")" ]; then
            echo
            echo "## The builds that failed, notes"
            cat "$W/fails/$group"-*.md
        fi
        # the ELF facts of the builds (elf_note), = where .text is that of the variant compared with
        if [ -s "$W/elf/$group" ]; then
            echo
            echo "## The ELF facts of the builds"
            echo
            echo "type: DYN with an interpreter is PIE, EXEC is no PIE, DYN without one a library; SSP: the imports of __stack_chk_fail; FORTIFY: the imports of __*_chk; .text: its bytes; code: the SHA-256 (16 digits) of the disassembly without addresses, numbers and symbols (code_sum), \"=\" when it is that of the variant compared with: the same instructions"
            echo
            echo "| program | variant | file | type | interpreter | RELRO | BIND_NOW | SSP | FORTIFY | .text bytes | code |"
            echo "|---|---|---|---|---|---|---|--:|--:|--:|---|"
            awk -F '\t' -v cm="$(for _v in $variants_all; do printf '%s=%s ' "$_v" "$(cmp_of "$_v")"; done)" '
                BEGIN { n = split(cm, a, " "); for (i = 1; i <= n; i++) { split(a[i], b, "="); c[b[1]] = b[2] } }
                NR == FNR { s[$1, $2] = $11; next }
                { x = $11; o = c[$2]; if (o != "" && o != $2 && ((($1, o) in s)) && s[$1, o] == $11) x = x " (= " o ")"
                  printf "| %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |\n", $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, x }' \
                "$W/elf/$group" "$W/elf/$group"
        fi
        # the variants measured: those built but a -xfmt one dropped by fmt_drop
        shown="$(for _v in $variants_all; do case " $dropped " in *" $_v "*) ;; *) printf '%s ' "$_v" ;; esac; done)"
        ls "$raw" | cut -d '|' -f 1 | sort -u | while IFS= read -r p; do
            echo
            echo "## $p"
            echo
            rest_v="$(echo " $shown " | sed "s/ $base / /")"
            h="| benchmark | unit |"; l="|---|---|"
            for v in $shown; do h="$h $v |"; l="$l--:|"; done
            for v in $rest_v; do h="$h $v against $(cmp_of "$v") |"; l="$l--:|"; done
            for v in $shown; do h="$h spread $v |"; l="$l--:|"; done
            echo "$h"; echo "$l"
            ls "$raw" | awk -F '|' -v p="$p" '$1 == p { print $2 "|" $3 "|" $4 }' | sort -u | while IFS= read -r b; do
                n="${b%%|*}"; rest="${b#*|}"; u="${rest%%|*}"; d="${rest#*|}"
                a0="$(median "$raw/$p|$n|$u|$d|$base" 2> /dev/null)"
                row="| $n | $u | ${a0:--} |"; pcts=""; sps="$(spread "$raw/$p|$n|$u|$d|$base" 2> /dev/null) |"
                for v in $rest_v; do
                    g="$(median "$raw/$p|$n|$u|$d|$v" 2> /dev/null)"
                    a="$(median "$raw/$p|$n|$u|$d|$(cmp_of "$v")" 2> /dev/null)"
                    pct="$(awk -v a="${a:-0}" -v g="${g:-0}" -v d="$d" 'BEGIN {
                        if (a == 0 || g == 0) { print "-"; exit }
                        if (d == "lower") x = (g / a - 1) * 100; else x = (a / g - 1) * 100
                        printf "%+.1f%%\n", x }')"
                    row="$row ${g:--} |"; pcts="$pcts $pct |"
                    sps="$sps $(spread "$raw/$p|$n|$u|$d|$v" 2> /dev/null || echo -) |"
                done
                echo "$row$pcts $sps"
            done
        done
        echo
        echo "## The raw values (a line per round)"
        echo
        echo '```'
        for f in "$raw"/*; do [ -f "$f" ] && echo "${f##*/}: $(tr '\n' ' ' < "$f")"; done
        echo '```'
    } >> "$out"
}

# ---------------------------------------------------------------- compress
g_compress() {
    fetch zstd-1.5.7.tar.zst 5b331d961d6989dc21bb03397fc7a2a4d86bc65a14adc5ffbbce050354e30fd2 \
        https://github.com/facebook/zstd/releases/download/v1.5.7/zstd-1.5.7.tar.zst
    fetch lz4-1.11.1.tar.gz 683fed08a844ad012196381e40badf80c0bbe4962959761416d41c9e67d77ec7 \
        https://github.com/lz4/lz4/releases/download/v1.11.1/lz4-1.11.1.tar.gz
    fetch xxHash-0.8.4.tar.gz 5738270935e7c3d38a79b3adf7c9692566ce7895a25f67de43ad52ab504acd32 \
        https://github.com/Cyan4973/xxHash/archive/refs/tags/v0.8.4.tar.gz
    fetch brotli-1.2.1.tar.gz 98d35d11a78dc453aebb7d10c3748f3f73ff78c8267c0dc697b8631f67bf7e8f \
        https://github.com/google/brotli/archive/refs/tags/v1.2.1.tar.gz
    for v in $variants; do
        set_cc "$v"
        # LDFLAGS of the command line in the place of its own: its -pthread with them
        unpack zstd-1.5.7.tar.zst "$W/src/zstd-$v" && gmake -C "$W/src/zstd-$v/programs" -j"$ncpu" zstd \
            CC="$CC" CFLAGS="$CFLAGS" LDFLAGS="-pthread $LDFLAGS" > "$W/b-zstd-$v.log" 2>&1 || bfail "zstd $v" "$W/b-zstd-$v.log"
        unpack lz4-1.11.1.tar.gz "$W/src/lz4-$v" && gmake -C "$W/src/lz4-$v/programs" -j"$ncpu" lz4 \
            CC="$CC" CFLAGS="$CFLAGS" LDFLAGS="$LDFLAGS" > "$W/b-lz4-$v.log" 2>&1 || bfail "lz4 $v" "$W/b-lz4-$v.log"
        unpack xxHash-0.8.4.tar.gz "$W/src/xxhash-$v" && gmake -C "$W/src/xxhash-$v" -j"$ncpu" xxhsum \
            CC="$CC" CFLAGS="$CFLAGS" LDFLAGS="$LDFLAGS" > "$W/b-xxhash-$v.log" 2>&1 || bfail "xxhash $v" "$W/b-xxhash-$v.log"
        unpack brotli-1.2.1.tar.gz "$W/src/brotli-$v" && cmake -S "$W/src/brotli-$v" -B "$W/src/brotli-$v/_b" \
            -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_C_FLAGS_RELEASE="$CFLAGS -DNDEBUG" \
            -DCMAKE_EXE_LINKER_FLAGS="$LDFLAGS" \
            -DBUILD_SHARED_LIBS=OFF -DBROTLI_DISABLE_TESTS=ON > "$W/b-brotli-$v.log" 2>&1 &&
            ninja -C "$W/src/brotli-$v/_b" brotli >> "$W/b-brotli-$v.log" 2>&1 || bfail "brotli $v" "$W/b-brotli-$v.log"
        say "compress $v: zstd $(cc_of "$W/src/zstd-$v/programs/zstd"); brotli $(cc_of "$W/src/brotli-$v/_b/brotli")"
        elf_note zstd "$v" "$W/src/zstd-$v/programs/zstd"
        elf_note lz4 "$v" "$W/src/lz4-$v/programs/lz4"
        elf_note xxhsum "$v" "$W/src/xxhash-$v/xxhsum"
        elf_note brotli "$v" "$W/src/brotli-$v/_b/brotli"
    done
    export PATH="$PATH0"
    fmt_drop
    tar -cf - -C / usr/include usr/bin usr/lib 2> /dev/null | head -c 104857600 > "$W/corpus"
    head -c 20971520 "$W/corpus" > "$W/corpus20"
    for v in $variants; do "$W/src/brotli-$v/_b/brotli" -q 9 -c "$W/corpus" > "$W/corpus.br" && break; done
    for r in $(seq 1 "$rounds"); do
        say "compress: round $r of $rounds"
        for v in $(order "$r"); do
            z="$W/src/zstd-$v/programs/zstd"
            for l in 1 3 9 19; do
                # the last line of its progress (\r) is the result: "... (x2.887), 517.3 MB/s, 1902.4 MB/s"
                cpuset -l "$last" "$z" -b"$l" -e"$l" -T1 "$W/corpus" 2>&1 | tr '\r' '\n' | grep -E 'MB/s *, *[0-9.]+ MB/s' | tail -n 1 > "$W/zb"
                record zstd "-$l compress" MBps higher "$v" "$(sed -n -E 's/.*[ ,] *([0-9.]+) MB\/s *, *([0-9.]+) MB\/s.*/\1/p' "$W/zb")"
                record zstd "-$l decompress" MBps higher "$v" "$(sed -n -E 's/.*[ ,] *([0-9.]+) MB\/s *, *([0-9.]+) MB\/s.*/\2/p' "$W/zb")"
            done
            z="$W/src/lz4-$v/programs/lz4"
            for l in 1 9; do
                cpuset -l "$last" "$z" -b"$l" -e"$l" "$W/corpus" 2>&1 | tr '\r' '\n' | grep -E 'MB/s *, *[0-9.]+ MB/s' | tail -n 1 > "$W/zb"
                record lz4 "-$l compress" MBps higher "$v" "$(sed -n -E 's/.*[ ,] *([0-9.]+) MB\/s *, *([0-9.]+) MB\/s.*/\1/p' "$W/zb")"
                record lz4 "-$l decompress" MBps higher "$v" "$(sed -n -E 's/.*[ ,] *([0-9.]+) MB\/s *, *([0-9.]+) MB\/s.*/\2/p' "$W/zb")"
            done
            cpuset -l "$last" "$W/src/xxhash-$v/xxhsum" -b1,3,5,11 2>&1 | tr '\r' '\n' > "$W/xb"
            for a in XXH32 XXH64 XXH3_64b XXH128; do
                # the result of each: "11#XXH128   :   102400 ->   368844 it/s (36019.9 MiB/s)"
                # (its progress: "1-XXH128 ...")
                record xxhash "$a" MiBps higher "$v" "$(grep -E "#$a +:" "$W/xb" | tail -n 1 | sed -n -E 's/.*\( *([0-9.]+) MiB\/s\).*/\1/p')"
            done
            b="$W/src/brotli-$v/_b/brotli"
            timed "$v" brotli "-q 5 (100 MB)" cpuset -l "$last" "$b" -q 5 -c "$W/corpus"
            timed "$v" brotli "-q 9 (100 MB)" cpuset -l "$last" "$b" -q 9 -c "$W/corpus"
            timed "$v" brotli "-q 11 (20 MB)" cpuset -l "$last" "$b" -q 11 -c "$W/corpus20"
            timed "$v" brotli "-d (100 MB)" cpuset -l "$last" "$b" -d -c "$W/corpus.br"
        done
    done
}

# ---------------------------------------------------------------- redis
g_redis() {
    fetch redis-8.2.11.tar.gz fba14b77c4bdcb2d5418b6741fc0cdaac4b78bc73eab9b2e5f3c255d597f16fa \
        https://download.redis.io/releases/redis-8.2.11.tar.gz
    for v in $variants; do
        set_cc "$v"
        unpack redis-8.2.11.tar.gz "$W/src/redis-$v"
        # no debug (DEBUG of its Makefile is -g -ggdb), the malloc of libc (jemalloc)
        gmake -C "$W/src/redis-$v/src" -j"$ncpu" redis-server redis-benchmark MALLOC=libc \
            CC="$CC" CXX="$CXX" OPTIMIZATION=-O3 DEBUG= CFLAGS="$CFLAGS" CXXFLAGS="$CXXFLAGS" LDFLAGS="$LDFLAGS" \
            > "$W/b-redis-$v.log" 2>&1 || bfail "redis $v" "$W/b-redis-$v.log"
        say "redis $v: $(cc_of "$W/src/redis-$v/src/redis-server")"
        elf_note redis-server "$v" "$W/src/redis-$v/src/redis-server"
    done
    export PATH="$PATH0"
    fmt_drop
    rb="$W/src/redis-$base/src/redis-benchmark"
    tests="set,get,incr,lpush,rpush,lpop,rpop,sadd,hset,spop,zadd,lrange_100,mset"
    for r in $(seq 1 "$rounds"); do
        say "redis: round $r of $rounds"
        for v in $(order "$r"); do
            cpuset -l "$last" "$W/src/redis-$v/src/redis-server" --port 6390 --save '' --appendonly no \
                --daemonize no > "$W/redis-$v.log" 2>&1 &
            pid=$!
            sleep 2
            if ! kill -0 "$pid" 2> /dev/null; then
                say "redis $v: redis-server is not running (round $r): $(tail -n 3 "$W/redis-$v.log" | tr '\n' ' ' | cut -c1-300)"
                continue
            fi
            # at most 300 s (a round of a test takes 2 to 5): a server that stops answering
            # does not hold the group until the time of the job is over
            if ! timeout 300 cpuset -l "$others" "$rb" -p 6390 -q -n 6000000 -P 16 -c 50 -t "$tests" --csv 2> "$W/rb.err" > "$W/rb.csv"; then
                say "redis $v: redis-benchmark failed or ran out of 300 s (round $r): $(tail -n 2 "$W/rb.err" | tr '\n' ' ' | cut -c1-200); server: $(tail -n 2 "$W/redis-$v.log" | tr '\n' ' ' | cut -c1-200)"
            fi
            kill "$pid" 2> /dev/null; wait "$pid" 2> /dev/null
            # "test","rps",...: a test has spaces in its name ("LRANGE_100 (first 100 elements)")
            tr -d '"' < "$W/rb.csv" | awk -F ',' 'NR > 1 { print $2 "|" $1 }' | while IFS='|' read -r rps t; do
                record redis "$t" rps higher "$v" "$rps"
            done
        done
    done
}

# ---------------------------------------------------------------- postgresql
g_postgresql() {
    fetch postgresql-18.7.tar.bz2 441dfae4280cae3e0425e5f876f80559fb0731c140f1aae22b3e5a54d0411bfd \
        https://ftp.postgresql.org/pub/source/v18.7/postgresql-18.7.tar.bz2
    pw usershow pb > /dev/null 2>&1 || pw useradd pb -m -s /bin/sh
    for v in $variants; do
        set_cc "$v"
        unpack postgresql-18.7.tar.bz2 "$W/src/pg-$v"
        (cd "$W/src/pg-$v" && ./configure --prefix="$W/pg-$v" --without-icu --without-readline \
            --without-zlib --without-zstd --without-lz4 --without-openssl CC="$CC" CFLAGS="$CFLAGS" LDFLAGS="$LDFLAGS" &&
            gmake -j"$ncpu" && gmake install) > "$W/b-pg-$v.log" 2>&1 || { bfail "postgresql $v" "$W/b-pg-$v.log"; continue; }
        cfg_keep postgresql "$v" "$W/src/pg-$v/src/include/pg_config.h"
        say "postgresql $v: $(cc_of "$W/pg-$v/bin/postgres")"
        elf_note postgres "$v" "$W/pg-$v/bin/postgres"
        rm -rf "$W/pgdata-$v"; mkdir -p "$W/pgdata-$v" "$W/pgrun"; chown pb "$W/pgdata-$v" "$W/pgrun"; chmod 755 "$W"
        su -m pb -c "$W/pg-$v/bin/initdb -D $W/pgdata-$v -E UTF8 --no-locale" > "$W/initdb-$v.log" 2>&1 ||
            bfail "initdb $v" "$W/initdb-$v.log"
    done
    export PATH="$PATH0"
    fmt_drop
    pgb="$W/pg-$base/bin/pgbench"
    psql="$W/pg-$base/bin/psql"
    q="SELECT count(*), sum(i % 7), avg(i::numeric) FROM generate_series(1, 20000000) AS i"
    for r in $(seq 1 "$rounds"); do
        say "postgresql: round $r of $rounds"
        for v in $(order "$r"); do
            su -m pb -c "cpuset -l $last $W/pg-$v/bin/pg_ctl -D $W/pgdata-$v -l $W/pgrun/pg-$v.log -w -o '-p 5440 -c fsync=off \
                -c synchronous_commit=off -c full_page_writes=off -c shared_buffers=1GB -c max_connections=60' start" > /dev/null ||
                die "start postgresql $v"
            if [ "$r" = 1 ]; then su -m pb -c "$pgb -p 5440 -i -s 20 -q postgres" > /dev/null 2>&1; fi
            t="$(su -m pb -c "cpuset -l $others $pgb -p 5440 -S -M prepared -c 4 -j 3 -T 30 postgres" 2>/dev/null | sed -n -E 's/^tps = ([0-9.]+).*/\1/p')"
            record postgresql "pgbench -S (4 clients)" tps higher "$v" "$t"
            t="$(su -m pb -c "cpuset -l $others $pgb -p 5440 -M prepared -c 4 -j 3 -T 30 postgres" 2>/dev/null | sed -n -E 's/^tps = ([0-9.]+).*/\1/p')"
            record postgresql "pgbench TPC-B (4 clients, fsync off)" tps higher "$v" "$t"
            timed "$v" postgresql "generate_series 20M: count, sum, avg" su -m pb -c "$psql -p 5440 -X -q -d postgres -c '$q'"
            su -m pb -c "$W/pg-$v/bin/pg_ctl -D $W/pgdata-$v -w stop" > /dev/null
        done
    done
}

# ---------------------------------------------------------------- python
# py_one <variant> <CFLAGS>: Python of the variant into $W/py-<variant>, as the port; then the
# modules and pip in a venv of it (as pyperformance makes one for each benchmark); 1 when pip
# does not install wheel there, its error in the notes of the report
py_one() {
    _v="$1" _cf="$2"
    _lf="$(echo "$LDFLAGS" | sed -e 's/-pie //')"
    # LTO: the configure of Python 3.12 sets its flags for a $CC of *clang* (ThinLTO, and
    # llvm-ar as AR) or *gcc* (-flto -fuse-linker-plugin -ffat-lto-objects
    # -flto-partition=none) alone; with cc (the default of the ports, the official package
    # too) it builds without LTO, and so did clang19 in the runs up to 45907096652 (against
    # the LTO of clang23 and gcc16). clang19 as clang (of the base system), the llvm-ar of
    # each clang named; what configure took is said in the report
    _pycc="$CC" _pyar=""
    case "${_v%%-*}" in
    clang19) _pycc=clang; for _pyar in /usr/bin/llvm-ar /usr/bin/ar; do [ ! -x "$_pyar" ] || break; done ;;
    clang23) _pyar="$LLVM23/llvm-ar" ;;
    esac
    unpack Python-3.12.16.tar.xz "$W/src/py-$_v"
    rm -rf "$W/py-$_v" "$W/pyv-$_v"
    # and OPT="" (the flags of the environment alone) and no -g, as the port. Its Makefile does not
    # set CFLAGS and LDFLAGS (PY_CFLAGS: those of configure, then $(CFLAGS)): make takes them from
    # the environment, so these in the environment of make too, as MAKE_ENV of the port (up to
    # 45935459608 the environment of set_cc came last: _FORTIFY_SOURCE=2 and -fPIE in every
    # Python, and gcc16 aborted in the getsockname of sock_initobj, __chk_fail of <ssp/socket.h>)
    _pyl="-L/usr/local/lib -Wl,-rpath,$W/py-$_v/lib $_lf"
    (cd "$W/src/py-$_v" && sed -i '' -e 's|^\( *MULTIARCH=\).*--print-multiarch.*|\1|' configure &&
        env OPT= ac_cv_prog_cc_g=no LLVM_AR="$_pyar" ./configure --prefix="$W/py-$_v" --enable-shared --with-lto --with-ensurepip=install \
        CC="$_pycc" CFLAGS="$_cf" CPPFLAGS=-I/usr/local/include LDFLAGS="$_pyl" &&
        env CFLAGS="$_cf" LDFLAGS="$_pyl" gmake -j"$ncpu" && env CFLAGS="$_cf" LDFLAGS="$_pyl" gmake install) \
        > "$W/b-py-$_v.log" 2>&1 || { bfail "python $_v" "$W/b-py-$_v.log"; return 2; }
    cfg_keep python "$_v" "$W/src/py-$_v/pyconfig.h"
    echo "python $_v: CC=$_pycc; $(grep -E '^(AR|CONFIGURE_CFLAGS_NODIST|CONFIGURE_LDFLAGS_NODIST)=' "$W/src/py-$_v/Makefile" | sed -e 's/[[:space:]]\{1,\}/ /g' | tr '\n' ';')" >> "$W/fails/python-notes.md"
    say "python $_v: $(cc_of "$W/py-$_v/lib/libpython3.12.so.1.0"); $(tail -n 1 "$W/fails/python-notes.md")"
    elf_note libpython3.12.so.1.0 "$_v" "$W/py-$_v/lib/libpython3.12.so.1.0"
    elf_note python3.12 "$_v" "$W/py-$_v/bin/python3.12"
    # the modules pyperformance and pip need (_sqlite3 is the port databases/py-sqlite3, not built here)
    if ! "$W/py-$_v/bin/python3.12" -c 'import ssl, zlib, ctypes, hashlib, pyexpat, _json, _decimal' > "$W/pymod-$_v.log" 2>&1; then
        say "python $_v: modules: $(tail -n 2 "$W/pymod-$_v.log" | tr '\n' ' ')"
        { echo; echo "python $_v: a module does not load: $(tail -n 2 "$W/pymod-$_v.log" | tr '\n' ' ')"; echo '```'
            grep -E -A 12 'necessary bits|Failed to build|could not be imported|_ssl|_hashlib' "$W/b-py-$_v.log" | tail -n 40; echo '```'; } >> "$W/fails/python-notes.md"
    fi
    # pip in a venv of it (gcc16 of 45894371224, 45921274917 and 45929193188: RequirementsInstallationFailedError:
    # wheel in every benchmark; pip "Abort trap (core dumped)", exit 134, no traceback of faulthandler: the
    # abort2(2) of the checks of libc, which says why in the messages of the kernel); in a directory of its own
    # for its core: the reason of dmesg and the backtrace of lldb (of the base system) into the report
    mkdir -p "$W/pycore-$_v" && rm -f "$W/pycore-$_v"/*.core
    if (cd "$W/pycore-$_v" && "$W/py-$_v/bin/python3.12" -m venv "$W/pyv-$_v" && "$W/pyv-$_v/bin/python" -m pip install --no-cache-dir wheel) > "$W/pyv-$_v.log" 2>&1; then
        return 0
    fi
    say "python $_v: pip in a venv: $(tail -n 3 "$W/pyv-$_v.log" | tr '\n' ' ' | cut -c1-300)"
    {
        echo; echo "python $_v (CFLAGS $_cf): pip in a venv of it does not install wheel; its last lines, the kernel, the backtrace of its core:"; echo '```'
        tail -n 15 "$W/pyv-$_v.log"; echo '---'
        dmesg | grep -i -E 'abort2|detected|signal 6|python' | tail -n 6; echo '---'
        _core="$(ls "$W/pycore-$_v"/*.core 2> /dev/null | head -n 1)"
        if [ -n "$_core" ] && command -v lldb > /dev/null; then
            lldb --batch -o 'bt 40' -c "$_core" "$W/pyv-$_v/bin/python" 2>&1 | grep -v '^(lldb)' | tail -n 45
        else
            echo "no core ($(ls "$W/pycore-$_v" | tr '\n' ' ')) or no lldb"
        fi
        echo '```'
    } >> "$W/fails/python-notes.md"
    return 1
}

g_python() {
    fetch Python-3.12.16.tar.xz b5796915dc45ff745cfb4e990a7e7c93d6f546328a102ce31448d69ebc37575c \
        https://www.python.org/ftp/python/3.12.16/Python-3.12.16.tar.xz
    for v in $variants; do
        set_cc "$v"
        # as lang/python312: libpython3.12.so (--enable-shared) and LTO (the options of the
        # official package), no PIE (PIE_UNSAFE: GCC links the modules as programs with
        # -shared -pie), _FORTIFY_SOURCE=1 (level 2: __chk_fail of the getsockname of
        # <ssp/socket.h> with GCC, the port)
        _pyf="$(echo "$CFLAGS" | sed -e 's/ -fPIE//' -e 's/ -fPIC//' -e 's/-D_FORTIFY_SOURCE=2/-D_FORTIFY_SOURCE=1/')"
        # (2: the build failed, of a -nnpc variant: the group goes on without it, bfail)
        py_one "$v" "$_pyf"; _rc=$?
        if [ "$_rc" = 1 ] && [ "${v%%-*}" = gcc16 ]; then
            # gcc16 once more without _FORTIFY_SOURCE: measured if its pip works so, said
            say "python $v: again without _FORTIFY_SOURCE"
            if py_one "$v" "$(echo "$_pyf" | sed -e 's/ -D_FORTIFY_SOURCE=1//')"; then
                echo "python $v: its pip aborts with _FORTIFY_SOURCE=1 (above); measured the build without _FORTIFY_SOURCE" >> "$W/fails/python-notes.md"
            else
                echo "python $v: its pip aborts with _FORTIFY_SOURCE=1 and without it (above): not measured" >> "$W/fails/python-notes.md"
            fi
        fi
    done
    export PATH="$PATH0"
    fmt_drop
    python3 -m venv "$W/pt" && "$W/pt/bin/pip" -q install pyperformance > "$W/pip.log" 2>&1 || bfail "pip install pyperformance" "$W/pip.log"
    benches="chaos deltablue fannkuch float go hexiom json_dumps json_loads nbody nqueens pickle_pure_python \
        raytrace regex_compile regex_v8 richards scimark spectral_norm unpack_sequence unpickle_pure_python \
        deepcopy generators coroutines pyflate logging"
    for r in $(seq 1 "$rounds"); do
        say "python: round $r of $rounds"
        for v in $(order "$r"); do
            for b in $benches; do
                rm -f "$W/pp.json"
                cpuset -l "$last" "$W/pt/bin/pyperformance" run --fast --python="$W/py-$v/bin/python3.12" -b "$b" \
                    -o "$W/pp.json" > "$W/pp-$v-$b.log" 2>&1 || {
                    say "python $v: $b failed: $(tail -n 3 "$W/pp-$v-$b.log" | tr '\n' ' ' | cut -c1-300)"; continue; }
                "$W/pt/bin/python" -c '
import json, sys, statistics
d = json.load(open(sys.argv[1]))
for b in d["benchmarks"]:
    vals = [v for run in b["runs"] for v in run.get("values", [])]
    if vals:
        print(b.get("metadata", {}).get("name", d["metadata"].get("name", "?")), statistics.mean(vals))
' "$W/pp.json" | while read -r n t; do record python "$n" s lower "$v" "$t"; done
            done
        done
    done
}

# ---------------------------------------------------------------- magick
g_magick() {
    # download.imagemagick.org did not answer the runners (26.11.2026 20:46 and 21:20), the mirrors have
    # no older releases: then the tarballs of the releases of ImageMagick on GitHub (other bytes than
    # those of distinfo, the same release; their SHA-256 here, said in the report)
    fetch_try ImageMagick-7.1.2-35.tar.xz fce4636c81a3a4670ece47927f7ff924b94f09f8c7a92e6443579899713fd564 \
        https://download.imagemagick.org/archive/releases/ImageMagick-7.1.2-35.tar.xz ||
        { fetch ImageMagick-7.1.2-35.tar.xz 9554556c8cbf7d347cbd6bedae931ccf323a2bd5e0f08d4834856568ee19f080 \
            https://github.com/ImageMagick/ImageMagick/releases/download/7.1.2-35/ImageMagick-7.1.2-35.tar.xz
          echo "ImageMagick 7.1.2-35: the tarball of its release on GitHub (SHA-256 9554556c…), not that of distinfo (fce4636c…): download.imagemagick.org did not answer" >> "$out"; }
    fetch_try ImageMagick-6.9.13-60.tar.xz 8e25148ca3c0bc66bb5aa78c7e7a272b61d0d4a00f337e82dfbfeda28c845239 \
        https://download.imagemagick.org/archive/releases/ImageMagick-6.9.13-60.tar.xz ||
        { fetch ImageMagick-6.9.13-60.tar.xz 2a1367ecd77c73660c1c0e62660ff3c3c89f1ca686595de2d71be4229ad504ba \
            https://github.com/ImageMagick/ImageMagick6/releases/download/6.9.13-60/ImageMagick-6.9.13-60.tar.xz
          echo "ImageMagick 6.9.13-60: the tarball of its release on GitHub (SHA-256 2a1367ec…), not that of distinfo (8e25148c…): download.imagemagick.org did not answer" >> "$out"; }
    fetch GraphicsMagick-1.3.49.tar.xz 7efa070dc31116b4315061b39f84bc7181e8b060bf61214ec9af851131af9c81 \
        https://downloads.sourceforge.net/project/graphicsmagick/graphicsmagick/1.3.49/GraphicsMagick-1.3.49.tar.xz
    for v in $variants; do
        set_cc "$v"
        for m in im7:ImageMagick-7.1.2-35 im6:ImageMagick-6.9.13-60 gm:GraphicsMagick-1.3.49; do
            k="${m%%:*}"; d="${m#*:}"
            unpack "$d.tar.xz" "$W/src/$k-$v"
            (cd "$W/src/$k-$v" && ./configure --prefix="$W/$k-$v" --disable-shared --enable-static --without-modules \
                --disable-openmp --without-magick-plus-plus --without-perl --without-x --disable-docs \
                CC="$CC" CXX="$CXX" CFLAGS="$CFLAGS" CXXFLAGS="$CXXFLAGS" LDFLAGS="$LDFLAGS" && gmake -j"$ncpu" && gmake install) \
                > "$W/b-$k-$v.log" 2>&1 || { bfail "$k $v" "$W/b-$k-$v.log"; continue; }
            for _cfh in config/config.h magick/magick_config.h; do cfg_keep "$k" "$v" "$W/src/$k-$v/$_cfh"; done
        done
        say "magick $v: $(cc_of "$W/im7-$v/bin/magick")"
        elf_note magick "$v" "$W/im7-$v/bin/magick"
        elf_note convert "$v" "$W/im6-$v/bin/convert"
        elf_note gm "$v" "$W/gm-$v/bin/gm"
    done
    export PATH="$PATH0"
    fmt_drop
    "$W/im7-$base/bin/magick" -seed 1 -size 4000x3000 plasma:fractal "$W/in.miff" || die "the picture"
    ops="resize50:-resize 50%
resize200:-resize 200%
blur:-blur 0x3
sharpen:-unsharp 0x2+1+0
rotate:-rotate 33
gray:-colorspace Gray
modulate:-modulate 110,120,90"
    for r in $(seq 1 "$rounds"); do
        say "magick: round $r of $rounds"
        for v in $(order "$r"); do
            printf '%s\n' "$ops" | while IFS=: read -r n op; do
                # shellcheck disable=SC2086
                timed5 "$v" ImageMagick7 "$n ($op)" cpuset -l "$last" "$W/im7-$v/bin/magick" "$W/in.miff" $op null:
                # shellcheck disable=SC2086
                timed5 "$v" ImageMagick6 "$n ($op)" cpuset -l "$last" "$W/im6-$v/bin/convert" "$W/in.miff" $op null:
                # shellcheck disable=SC2086
                timed5 "$v" GraphicsMagick "$n ($op)" cpuset -l "$last" "$W/gm-$v/bin/gm" convert "$W/in.miff" $op null:
            done
        done
    done
}

# ---------------------------------------------------------------- vips
g_vips() {
    fetch vips-8.18.7.tar.xz 5baaead3b0bb20ffdb9e9ff09aa9fda08620923df77b63b436654cb5e0b3bf94 \
        https://github.com/libvips/libvips/releases/download/v8.18.7/vips-8.18.7.tar.xz
    for v in $variants; do
        set_cc "$v"
        unpack vips-8.18.7.tar.xz "$W/src/vips-$v"
        # the flags of the environment (-Doptimization=plain); every automatic feature off
        # (the loaders of the formats: the benchmarks read and write the format of vips)
        (cd "$W/src/vips-$v" && meson setup _b --prefix="$W/vips-$v" --libdir=lib --buildtype=release \
            -Doptimization=plain --auto-features=disabled -Ddeprecated=false -Dexamples=false \
            -Dcplusplus=false && ninja -C _b && ninja -C _b install) > "$W/b-vips-$v.log" 2>&1 || { bfail "vips $v" "$W/b-vips-$v.log"; continue; }
        cfg_keep vips "$v" "$W/src/vips-$v/_b/config.h"
        say "vips $v: $(cc_of "$W/vips-$v/lib/libvips.so.42")"
        elf_note libvips.so.42 "$v" "$W/vips-$v/lib/libvips.so.42"
        elf_note vips "$v" "$W/vips-$v/bin/vips"
    done
    export PATH="$PATH0"
    fmt_drop
    pbrd
    V="$W/vips-$base/bin/vips"
    # a picture of 4000x3000, three bands of 8 bits, sRGB
    L="$W/vips-$base/lib"
    LD_LIBRARY_PATH="$L" "$V" gaussnoise /mnt/pbrd/n.v 4000 3000 --mean 128 --sigma 40 &&
        LD_LIBRARY_PATH="$L" "$V" bandjoin "/mnt/pbrd/n.v /mnt/pbrd/n.v /mnt/pbrd/n.v" /mnt/pbrd/n3.v &&
        LD_LIBRARY_PATH="$L" "$V" cast /mnt/pbrd/n3.v /mnt/pbrd/u.v uchar &&
        LD_LIBRARY_PATH="$L" "$V" copy /mnt/pbrd/u.v /mnt/pbrd/in.v --interpretation srgb || die "the picture of vips"
    export VIPS_CONCURRENCY=1
    for r in $(seq 1 "$rounds"); do
        say "vips: round $r of $rounds"
        for v in $(order "$r"); do
            x="$W/vips-$v/bin/vips"; l="$W/vips-$v/lib"
            timed5 "$v" vips "resize 0.5 (lanczos3)" env LD_LIBRARY_PATH="$l" cpuset -l "$last" "$x" resize /mnt/pbrd/in.v /mnt/pbrd/o.v 0.5
            timed5 "$v" vips "resize 2.0 (lanczos3)" env LD_LIBRARY_PATH="$l" cpuset -l "$last" "$x" resize /mnt/pbrd/in.v /mnt/pbrd/o.v 2.0
            timed5 "$v" vips "gaussblur 3" env LD_LIBRARY_PATH="$l" cpuset -l "$last" "$x" gaussblur /mnt/pbrd/in.v /mnt/pbrd/o.v 3
            timed5 "$v" vips "sharpen" env LD_LIBRARY_PATH="$l" cpuset -l "$last" "$x" sharpen /mnt/pbrd/in.v /mnt/pbrd/o.v
            timed5 "$v" vips "rotate 33" env LD_LIBRARY_PATH="$l" cpuset -l "$last" "$x" rotate /mnt/pbrd/in.v /mnt/pbrd/o.v 33
            timed5 "$v" vips "colourspace lab" env LD_LIBRARY_PATH="$l" cpuset -l "$last" "$x" colourspace /mnt/pbrd/in.v /mnt/pbrd/o.v lab
        done
    done
}

# ---------------------------------------------------------------- the groups of tools/prog-bench/
# run_group: the builds (or those of the split builds unpacked), the benchmarks, the report;
# with build <variant>, the builds of the variant packed for the job of the measurements
run_group() {
    g_need
    if [ "$mode" = build ]; then
        g_build "$bvariant"
        export PATH="$PATH0"
        keep=""
        if [ -n "$(ls "$W/ok" | grep "^$group-.*-$bvariant\$")" ]; then
            for f in $(g_keep "$bvariant"); do keep="$keep ${f#/}"; done
        fi
        # the markers of the builds and the failures go too: the job of the measurements
        # reports them
        # shellcheck disable=SC2086
        tar -c --zstd -f "$P/$group-$bvariant.tar" -C / $keep "${W#/}/ok" "${W#/}/fails" "${W#/}/cfg" ||
            die "cannot pack the builds of $group by $bvariant"
        say "packed: $(ls -l "$P/$group-$bvariant.tar" | awk '{ print $5 }') bytes ($keep)"
        {
            echo "# prog-bench: the builds of $group by $bvariant"
            echo
            echo "FreeBSD $(uname -r), $(sysctl -n hw.model), $ncpu CPUs; flags: $F; LDFLAGS $LF"
            echo
            for p in $g_progs; do
                if have "$p" "$bvariant"; then echo "- $p: built"; else echo "- $p: FAIL"; fi
            done
            [ ! -f "$W/fails/$group-$bvariant.md" ] || cat "$W/fails/$group-$bvariant.md"
        } >> "$out"
        return 0
    fi
    if [ -n "${PB_SPLIT:-}" ] || ls "$P/$group"-*.tar > /dev/null 2>&1; then
        # the split builds: each variant from its own job
        for v in $variants; do
            if [ -f "$P/$group-$v.tar" ]; then
                tar -x --zstd -f "$P/$group-$v.tar" -C / || die "cannot unpack the builds of $group by $v"
                say "the builds of $v unpacked ($group-$v.tar)"
            else
                { echo; echo "FAIL: no builds of $group by $v: see the report of its job of builds ($group-build-$v)"; } >> "$W/fails/$group-$v.md"
            fi
        done
    else
        for v in $variants; do g_build "$v"; done
    fi
    export PATH="$PATH0"
    # a program without the build of the base of the comparison is not measured
    for p in $g_progs; do
        if ! have "$p" "$base"; then
            rm -f "$W/ok/$group-$p-"*
            echo "$p: no build by $base, the base of the comparison: not measured" >> "$W/fails/$group-notes.md"
            say "$p: no build by $base: not measured"
        fi
    done
    g_bench
    report
}

say "group $group ($mode), $rounds rounds, $ncpu CPUs, variants: $variants; cc: $(cc --version | head -n 1)${gcc_bin:+; gcc16: $("$gcc_bin" --version | head -n 1)}$( [ -x "$LLVM23/clang" ] && printf '; clang23: %s' "$("$LLVM23/clang" --version | head -n 1)")"
case "$group" in
compress|redis|postgresql|python|magick|vips)
    [ "$mode" = bench ] || die "the group $group has no split builds"
    "g_$group"
    report ;;
*)
    gf="$top/tools/prog-bench/$group.sh"
    [ -f "$gf" ] || gf="$top/tools/prog-bench/$(echo "$group" | sed -E 's/[0-9]+$//').sh"
    [ -f "$gf" ] || die "unknown group $group (compress redis postgresql python magick vips, or tools/prog-bench/<group>.sh)"
    # their benchmarks run tools of the builds of clang19 (erlc, smtp-source, git, named...)
    if [ "$mode" = bench ] && [ -z "${PB_SPLIT:-}" ]; then
        case " $variants_all " in *" clang19 "*) ;; *) die "the groups of tools/prog-bench/ run tools of the builds of clang19: PB_VARIANTS without clang19 ($variants_all)" ;; esac
    fi
    # their builds name the compilers alone (ffmpeg.sh: the archiver of each)
    case " $variants_all " in *-nnpc\ *|*-x*) die "the -nnpc and -x variants are for the groups of this file only ($variants_all)" ;; esac
    # shellcheck disable=SC1090
    . "$gf"
    run_group ;;
esac
say "the report: $out"
