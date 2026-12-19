# SPDX-License-Identifier: BSD-2-Clause
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
# tools/prog-bench/tbcload.sh: the group tbcload of tools/prog-bench.sh (sourced by it):
# tbcload 1.7 (lang/tcl86-tbcload: lib/tbcload of ActiveState/teapot at da0dc90) built by each
# compiler as the port builds it (its patches; TEA: no -O2 of its own after the CFLAGS,
# SHLIB_LD with the LDFLAGS but -pie, the library named by PKG_LIB_FILE, -std=gnu17), into
# Tcl 8.6 of the package tcl86 (lang/tcl86 of this tree, of the repository azbsd; the
# report names the repository of each package). Until 02.12.2026 also into Tcl 8.4.20
# (lang/tcl84, removed that day and back on 03.12.2026 with lang/tcl84-tbcload for a test
# beside Tcl 8.6, not for this benchmark). The benchmark: the decoding of byte code, 34 of the 37 .tbc
# files of the tests of tbcload (tests/tbc10: procomp 1.0, the format of Tcl 8.0, with the
# procs, loops and expressions of tests/tcl) evaluated from memory again and again in one
# tclsh, on the last CPU, its own time; the interpreter is the same for the three, so what
# differs is the code of tbcload (the decoding, the ByteCode, the procs it makes).

g_progs="tbcload86"

g_need() {
    need tcl86
}

tbc_teapot=ActiveState-teapot-da0dc90_GH0.tar.gz
tbc_teapot_sum=d423e35f77a6ac8c22cf334c333f936b045ec383e993181df27539384fc05bd4

# tbc_one <variant> <name> <dir of tclConfig.sh> <dir of tcl.h>: tbcload by the compiler of
# the variant
tbc_one() {
    _v="$1" _n="$2" _t="$3" _i="$4"
    _s="$W/src/$_n-$_v"
    rm -rf "$_s"; mkdir -p "$_s"
    tar -xf "$W/dist/$tbc_teapot" -C "$_s" --strip-components 3 '*/lib/tbcload/*' || die "cannot unpack lib/tbcload of $tbc_teapot"
    _b="$W/b-$_n-$_v.log"
    : > "$_b"
    for p in "$top"/lang/tcl86-tbcload/files/patch-*; do
        [ -f "$p" ] || continue
        (cd "$_s" && patch -s -p0 < "$p") >> "$_b" 2>&1 || echo "FAIL: ${p##*/}" >> "$_b"
    done
    _lf="$(printf '%s\n' $LDFLAGS | grep -v -x -e -pie | tr '\n' ' ')"
    if (cd "$_s" && env CFLAGS="$CFLAGS -std=gnu17" ./configure --with-tcl="$_t" --with-tclinclude="$_i" --prefix="$W/$_n-$_v" \
            --enable-threads --disable-symbols &&
        gmake CFLAGS_DEFAULT= SHLIB_LD="$CC -shared $_lf" PKG_LIB_FILE=libtbcload1.7.so binaries) >> "$_b" 2>&1 &&
        [ -f "$_s/libtbcload1.7.so" ] && ! grep -q '^FAIL: ' "$_b"; then
        bok "$_n" "$_v" "$_s/libtbcload1.7.so"
    else
        bno "$_n" "$_v" "$_b"
    fi
}

g_build() {
    fetch "$tbc_teapot" "$tbc_teapot_sum" "https://codeload.github.com/ActiveState/teapot/tar.gz/da0dc90"
    set_cc "$1"
    tbc_one "$1" tbcload86 /usr/local/lib/tcl8.6 /usr/local/include/tcl8.6
}

g_keep() { echo "$W/src/tbcload86-$1"; }

g_bench() {
    # the test files: from the tarball, once
    rm -rf "$W/tbc10"; mkdir -p "$W/tbc10"
    tar -xf "$W/dist/$tbc_teapot" -C "$W/tbc10" --strip-components 5 '*/lib/tbcload/tests/tbc10/*' || die "cannot unpack tests/tbc10"
    cat > "$W/pb-tbc.tcl" << 'EOF'
# pb-tbc.tcl <library> <dir of .tbc> <times>: the seconds of evaluating each .tbc file of
# the dir that many times (from memory, at the global level, as source does), after one
# round not counted. Its own variables are those of a proc: the files set variables of
# the global level (err, m). Not the files that rename proc, set or break for a while
# (procRedef, procRedefNub, procepc1, procepc2) nor the one of the slave interpreters
# (interp: it measures their creation)
proc pb_run {lib dir n} {
    load $lib
    set files {}
    foreach f [lsort [glob -directory $dir *.tbc]] {
        if {[lsearch -exact {procRedef procRedefNub procepc1 procepc2 interp} [file rootname [file tail $f]]] >= 0} continue
        set fh [open $f]; set code($f) [read $fh]; close $fh
        lappend files $f
    }
    set nerr 0
    foreach f $files { if {[catch {uplevel #0 $code($f)}]} { incr nerr } }
    set t0 [clock clicks -milliseconds]
    for {set i 0} {$i < $n} {incr i} {
        foreach f $files { catch {uplevel #0 $code($f)} }
    }
    puts [format %.4f [expr {([clock clicks -milliseconds] - $t0) / 1000.0}]]
    puts stderr "files [llength $files], with an error in the first round: $nerr"
}
foreach {lib dir n} $argv break
pb_run $lib $dir $n
EOF
    for r in $(seq 1 "$rounds"); do
        say "tbcload: round $r of $rounds"
        for v in $(order "$r"); do
            if have tbcload86 "$v"; then
                _t="$(cpuset -l "$last" /usr/local/bin/tclsh8.6 "$W/pb-tbc.tcl" "$W/src/tbcload86-$v/libtbcload1.7.so" "$W/tbc10" 5000 2> "$W/cmd.err" | head -n 1)"
                [ -n "$_t" ] || say "tbcload86 $v: failed: $(head -n 2 "$W/cmd.err" | tr '\n' ' ' | cut -c1-300)"
                [ "$r" = 1 ] && say "tbcload86 $v: $(tail -n 1 "$W/cmd.err")"
                record tbcload86 "34 .tbc files × 5000, Tcl 8.6" s lower "$v" "$_t"
            fi
        done
    done
}
