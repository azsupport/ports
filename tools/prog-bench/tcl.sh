# SPDX-License-Identifier: BSD-2-Clause
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
# tools/prog-bench/tcl.sh: the group tcl of tools/prog-bench.sh (sourced by it): Tcl 8.6.18,
# the last release of Tcl 8.6, as lang/tcl86 builds it (the official port of the pinned
# freebsd-ports f8c5246e24: its distinfo, its five patches from raw.githubusercontent.com,
# the seds of its post-patch and post-configure, its configure: shared, threads, no
# symbols, no DTrace; without the packages its tarball bundles, as the port), built by each
# compiler. The benchmarks are those Tcl 8.4.20 was measured with in the group lang until
# 02.12.2026 (string, list, expr, array, regexp), with two to three times their work, two
# seconds and more each: a script each, on the last CPU, its own time without the start of
# the interpreter.

g_progs="tcl86"
TCL_FP=https://raw.githubusercontent.com/freebsd/freebsd-ports/f8c5246e242d8f7e119ad25c88342d6ce9957d93

g_need() { :; }

g_build() {
    _v="$1"
    set_cc "$_v"
    # ar and ranlib of the base system, as the port has them (no LTO; gcc-ranlib16 takes the
    # ranlib of the base system by the PATH, which knows no --plugin: 46924880638)
    unset AR NM RANLIB
    fetch tcl8.6.18-src.tar.gz 14f9af32b1767ff718477a8f974ad03c34341097e6b43f4ce54644ee974e268e \
        https://downloads.sourceforge.net/project/tcl/Tcl/8.6.18/tcl8.6.18-src.tar.gz https://prdownloads.sourceforge.net/tcl/tcl8.6.18-src.tar.gz
    unpack tcl8.6.18-src.tar.gz "$W/src/tcl86-$_v"
    _b="$W/b-tcl86-$_v.log"
    : > "$_b"
    # the patches of the official port (-p0 at the top of the sources)
    mkdir -p "$W/dist/fp/lang/tcl86"
    for _f in patch-generic-tclPort.h patch-unix-Makefile.in patch-unix-configure patch-unix-installManPage patch-unix-tclUnixInit.c; do
        [ -s "$W/dist/fp/lang/tcl86/$_f" ] || curl -fsSL --retry 3 -o "$W/dist/fp/lang/tcl86/$_f" "$TCL_FP/lang/tcl86/files/$_f" ||
            { echo "FAIL: cannot download lang/tcl86/files/$_f" >> "$_b"; continue; }
        (cd "$W/src/tcl86-$_v" && patch -s -p0 < "$W/dist/fp/lang/tcl86/$_f") >> "$_b" 2>&1 || echo "FAIL: $_f" >> "$_b"
    done
    _p="$W/tcl86-$_v"
    # post-patch of the port: tclConfig.sh names the installed tree, the modules beside the
    # library; its LDFLAGS (-Wl,-z,muldefs); post-configure: memmove() and string.h of the
    # libc, which its configure does not find with the compilers of today, and no objects of
    # compat/; SHORT_TCL_VER and MAN_SUFFIX: the MAKE_ENV of the port (the names of the
    # library, libtcl86.so.1, and of the manual pages)
    if (cd "$W/src/tcl86-$_v/unix" &&
        sed -i '' -e 's|@TCL_BUILD_LIB_SPEC@|@TCL_LIB_SPEC@|' -e 's|@TCL_BUILD_STUB_LIB_SPEC@|@TCL_STUB_LIB_SPEC@|' \
            -e 's|@TCL_BUILD_STUB_LIB_PATH@|@TCL_STUB_LIB_PATH@|' -e "s|@TCL_SRC_DIR@|$_p/include/tcl8.6|" tclConfig.sh.in &&
        sed -i '' -e 's|MODULE_INSTALL_DIR)/8.[56]|SCRIPT_INSTALL_DIR)|' Makefile.in &&
        env LDFLAGS="$LDFLAGS -Wl,-z,muldefs" ./configure --prefix="$_p" --enable-shared --enable-threads --disable-symbols \
            --disable-dtrace --enable-man-suffix=.tcl86 --includedir="$_p/include/tcl8.6" &&
        sed -i '' -e 's,-DNO_MEMMOVE=1,,' -e 's,-DNO_STRING_H=1,,' -e 's,^COMPAT_OBJS.*,,' Makefile &&
        gmake -j"$ncpu" SHORT_TCL_VER=86 MAN_SUFFIX=.tcl86 &&
        gmake SHORT_TCL_VER=86 MAN_SUFFIX=.tcl86 install-binaries install-libraries install-private-headers) >> "$_b" 2>&1 &&
        ! grep -q '^FAIL: ' "$_b" && [ -x "$_p/bin/tclsh8.6" ] &&
        [ "$(echo 'puts [info patchlevel]' | "$_p/bin/tclsh8.6" 2>> "$_b")" = 8.6.18 ]; then
        bok tcl86 "$_v" "$(ls "$_p"/lib/libtcl86.so* | head -n 1)"
    else
        bno tcl86 "$_v" "$_b"
    fi
    # its configure puts its findings into DEFS of the Makefile (no config.h)
    grep '^DEFS' "$W/src/tcl86-$_v/unix/Makefile" 2> /dev/null | tr ' ' '\n' |
        sed -n -E 's/^-D([A-Za-z0-9_]+)=?(.*)$/#define \1 \2/p' > "$W/tcl86-defs-$_v.h"
    cfg_keep tcl86 "$_v" "$W/tcl86-defs-$_v.h"
    rm -rf "$W/src/tcl86-$_v"
}

g_keep() { echo "$W/tcl86-$1"; }

# run1 <variant> <program> <bench> <command>...: the time the script prints
run1() {
    _v="$1" _p="$2" _b="$3"; shift 3
    _t="$(cpuset -l "$last" "$@" 2> "$W/cmd.err" | head -n 1)"
    [ -n "$_t" ] || say "$_p $_b $_v: failed: $(tail -n 3 "$W/cmd.err" | tr '\n' ' ' | cut -c1-300)"
    record "$_p" "$_b" s lower "$_v" "$_t"
}

g_bench() {
    cat > "$W/pb.tcl" << 'EOF'
set n [lindex $argv 0]; set t0 [clock clicks -milliseconds]; set sink 0
proc fib {x} { if {$x < 2} { return $x }; return [expr {[fib [expr {$x - 1}]] + [fib [expr {$x - 2}]]}] }
switch -- $n {
    string { for {set k 0} {$k < 45} {incr k} { set s ""; for {set i 0} {$i < 100000} {incr i} { append s "word[expr {$i % 100}] " }
        set u [string map {word w} $s]; regsub -all {w(9[0-9])} $u {x\1} u; incr sink [string length $u]; incr sink [string first word99 $s] } }
    list { set l {}; for {set i 0} {$i < 3000000} {incr i} { lappend l [expr {($i * 7919) % 1000003}] }
        set s [lsort -integer $l]; incr sink [lindex $s 0]; incr sink [lsearch -exact $l 999]; set j [join $s ,]; incr sink [llength [split $j ,]] }
    expr { set x 0.0; for {set i 0} {$i < 6000000} {incr i} { set x [expr {$x + ($i % 7) * 1.5 - $i / 3.0}] }; set sink [expr {int($x) % 1000}]; incr sink [fib 25] }
    array { for {set i 0} {$i < 3000000} {incr i} { set a(k$i) $i }; for {set i 0} {$i < 3000000} {incr i} { incr sink $a(k$i) } }
    regexp { for {set i 0} {$i < 300000} {incr i} { if {[regexp {^(\d+)\.(\d+) GET (/[a-z]+/(\d+))} "10.$i GET /videos/$i/clip.mp4" -> a b c d]} { incr sink [string length $c] } } }
}
puts [format %.4f [expr {([clock clicks -milliseconds] - $t0) / 1000.0}]]
if {$sink == -1} { puts $sink }
EOF
    for r in $(seq 1 "$rounds"); do
        say "tcl: round $r of $rounds"
        for v in $(order "$r"); do
            if have tcl86 "$v"; then
                for b in string list expr array regexp; do run1 "$v" tcl86 "$b" "$W/tcl86-$v/bin/tclsh8.6" "$W/pb.tcl" "$b"; done
            fi
        done
    done
}
