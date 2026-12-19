# SPDX-License-Identifier: BSD-2-Clause
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
# tools/prog-bench/uriparser.sh: the group uriparser of tools/prog-bench.sh (sourced by it): uriparser
# 1.0.3 (net/uriparser of this tree since 19.12.2026, for ext/uri of PHP 8.5: its release tarball,
# the SHA-256 of its distinfo), the choice of the compiler of a new port (CLAUDE.md of
# azsupport/azsupport, «Новый порт»). Its shared library built by each compiler as the port builds
# it: its patches (net/uriparser/files), CMake, Release with -DNDEBUG only (Mk/Uses/cmake.mk), the
# flags of the ports (those of tools/prog-bench.sh and -fno-delete-null-pointer-checks -Wformat
# -Wformat-security of tools/make.conf.in, $NNPC), no -pie for the library (its link is -shared),
# no documentation and no tests; a driver, tools/prog-bench/uriparser.c, built by the same compiler
# against it (its run path: the report names the library each loads). The benchmark: the work of
# the library with no input or output, as ext/uri of PHP 8.5 asks it - parse, normalize, resolve
# (RFC 3986 5.4), query, escape (the head of uriparser.c) - on the last CPU, each line of its
# output a benchmark of its own.

g_progs="uriparser"

g_need() { need cmake-core ninja; }

up_dist=uriparser-1.0.3.tar.xz
up_sum=a327e438e238d6c9093f1845acc44dec20d4264639a3de1f3caf0927bd852e3b

g_build() {
    fetch "$up_dist" "$up_sum" https://github.com/uriparser/uriparser/releases/download/uriparser-1.0.3/uriparser-1.0.3.tar.xz
    set_cc "$1"
    _v="$1" _s="$W/src/uriparser-$1" _p="$W/uriparser-$1" _b="$W/b-uriparser-$1.log"
    unpack "$up_dist" "$_s"
    rm -rf "$_p"; mkdir -p "$_p/bin"
    _cf="$CFLAGS $NNPC"
    # shellcheck disable=SC2086
    _lf="$(printf '%s\n' $LDFLAGS | grep -v -x -e -pie | tr '\n' ' ')"
    : > "$_b"
    for p in "$top"/net/uriparser/files/patch-*; do
        [ -f "$p" ] || continue
        (cd "$_s" && patch -s -p0 < "$p") >> "$_b" 2>&1 || echo "FAIL: ${p##*/}" >> "$_b"
    done
    # shellcheck disable=SC2086
    if ! grep -q '^FAIL: ' "$_b" &&
        env -u LDFLAGS CFLAGS="$_cf" cmake -S "$_s" -B "$_s/_pb" -G Ninja -DCMAKE_BUILD_TYPE=Release \
            -DCMAKE_C_FLAGS_RELEASE=-DNDEBUG -DCMAKE_INSTALL_PREFIX="$_p" -DCMAKE_INSTALL_LIBDIR=lib \
            -DCMAKE_SHARED_LINKER_FLAGS="$_lf" -DCMAKE_EXE_LINKER_FLAGS="$LDFLAGS" \
            -DURIPARSER_BUILD_DOCS=OFF -DURIPARSER_BUILD_TESTS=OFF >> "$_b" 2>&1 &&
        ninja -C "$_s/_pb" -v >> "$_b" 2>&1 && ninja -C "$_s/_pb" install >> "$_b" 2>&1 &&
        $CC $_cf -I"$_p/include" -o "$_p/bin/d-uriparser" "$top/tools/prog-bench/uriparser.c" $LDFLAGS \
            -L"$_p/lib" -Wl,-rpath,"$_p/lib" -luriparser >> "$_b" 2>&1 &&
        [ -f "$_p/lib/liburiparser.so.1.2.3" ] && ldd "$_p/bin/d-uriparser" | grep -q -F "$_p/lib/liburiparser.so.1"; then
        bok uriparser "$_v" "$_p/lib/liburiparser.so.1.2.3"
        say "uriparser $_v: the compile of UriParse.c: $(grep -m 1 -o -E '[^ ]*(clang|gcc|cc)[^ ]* .* -c [^ ]*UriParse\.c' "$_b" | cut -c1-600)"
    else
        bno uriparser "$_v" "$_b"
    fi
}

g_keep() { echo "$W/uriparser-$1"; }

g_bench() {
    for r in $(seq 1 "$rounds"); do
        say "uriparser: round $r of $rounds"
        for v in $(order "$r"); do
            have uriparser "$v" || continue
            if ! cpuset -l "$last" "$W/uriparser-$v/bin/d-uriparser" > "$W/up.out" 2> "$W/cmd.err"; then
                say "uriparser $v: failed: $(tail -n 3 "$W/cmd.err" | tr '\n' ' ' | cut -c1-300)"
            fi
            [ "$r" = 1 ] && say "uriparser $v: loads $(ldd "$W/uriparser-$v/bin/d-uriparser" | awk '/liburiparser/ { print $3 }'); $(tail -n 1 "$W/cmd.err")"
            while read -r _l; do
                record uriparser "${_l% *}" s lower "$v" "${_l##* }"
            done < "$W/up.out"
        done
    done
}
