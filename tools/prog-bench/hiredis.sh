# SPDX-License-Identifier: BSD-2-Clause
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
# tools/prog-bench/hiredis.sh: the group hiredis of tools/prog-bench.sh (sourced by it): hiredis
# 1.5.1 (databases/hiredis of this tree since 14.12.2026: the tag v1.5.1 of redis/hiredis, the
# SHA-256 of its distinfo), the choice of the compiler of a new port (CLAUDE.md of
# azsupport/azsupport, «Новый порт»; lib-bench.yml, the way of docs/compiler-choice for the
# libraries, fetches a key of the repository by a name main has no more). Its shared library
# built by each compiler as the port builds it: CMake, Release with -DNDEBUG only (Mk/Uses/cmake.mk),
# the flags of the ports (those of tools/prog-bench.sh and -fno-delete-null-pointer-checks
# -Wformat -Wformat-security of tools/make.conf.in, $NNPC), no -pie for the library (its link
# is -shared), the tests and the static library not built, no TLS (the code measured is that of
# libhiredis; libhiredis_ssl is the OpenSSL around a socket); a driver, tools/prog-bench/hiredis.c,
# built by the same compiler against it (its run path: the report names the library each
# loads). The benchmark: the work of the library with no network, commands formatted as
# redisCommandArgv and redisCommand do and pipelined replies read as redisGetReply does (status,
# integers, bulk strings of 100 B and 64 KB, arrays, maps of RESP3, nested arrays; the head of
# hiredis.c), on the last CPU, each line of its output a benchmark of its own.

g_progs="hiredis"

g_need() { need cmake-core ninja; }

hr_dist=redis-hiredis-v1.5.1_GH0.tar.gz
hr_sum=f5ec19151c0f4f15ca018c22b17b6f6739a672a4fc0c085b692aef69a154ebef

g_build() {
    fetch "$hr_dist" "$hr_sum" https://codeload.github.com/redis/hiredis/tar.gz/v1.5.1 \
        https://github.com/redis/hiredis/archive/refs/tags/v1.5.1.tar.gz
    set_cc "$1"
    _v="$1" _s="$W/src/hiredis-$1" _p="$W/hiredis-$1" _b="$W/b-hiredis-$1.log"
    unpack "$hr_dist" "$_s"
    rm -rf "$_p"; mkdir -p "$_p/bin"
    _cf="$CFLAGS $NNPC"
    # shellcheck disable=SC2086
    _lf="$(printf '%s\n' $LDFLAGS | grep -v -x -e -pie | tr '\n' ' ')"
    : > "$_b"
    # shellcheck disable=SC2086
    if env -u LDFLAGS CFLAGS="$_cf" cmake -S "$_s" -B "$_s/_pb" -G Ninja -DCMAKE_BUILD_TYPE=Release \
            -DCMAKE_C_FLAGS_RELEASE=-DNDEBUG -DCMAKE_INSTALL_PREFIX="$_p" -DCMAKE_INSTALL_LIBDIR=lib \
            -DCMAKE_SHARED_LINKER_FLAGS="$_lf" -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
            -DDISABLE_TESTS=ON -DENABLE_SSL=OFF -DENABLE_EXAMPLES=OFF -DENABLE_NUGET=OFF >> "$_b" 2>&1 &&
        ninja -C "$_s/_pb" -v >> "$_b" 2>&1 && ninja -C "$_s/_pb" install >> "$_b" 2>&1 &&
        $CC $_cf -I"$_p/include" -o "$_p/bin/d-hiredis" "$top/tools/prog-bench/hiredis.c" $LDFLAGS \
            -L"$_p/lib" -Wl,-rpath,"$_p/lib" -lhiredis >> "$_b" 2>&1 &&
        [ -f "$_p/lib/libhiredis.so.1.5.1" ] && ldd "$_p/bin/d-hiredis" | grep -q -F "$_p/lib/libhiredis.so.1"; then
        bok hiredis "$_v" "$_p/lib/libhiredis.so.1.5.1"
        say "hiredis $_v: the compile of read.c: $(grep -m 1 -o -E '[^ ]*(clang|gcc|cc)[^ ]* .* -c [^ ]*read\.c' "$_b" | cut -c1-600)"
    else
        bno hiredis "$_v" "$_b"
    fi
}

g_keep() { echo "$W/hiredis-$1"; }

g_bench() {
    for r in $(seq 1 "$rounds"); do
        say "hiredis: round $r of $rounds"
        for v in $(order "$r"); do
            have hiredis "$v" || continue
            if ! cpuset -l "$last" "$W/hiredis-$v/bin/d-hiredis" > "$W/hr.out" 2> "$W/cmd.err"; then
                say "hiredis $v: failed: $(tail -n 3 "$W/cmd.err" | tr '\n' ' ' | cut -c1-300)"
            fi
            [ "$r" = 1 ] && say "hiredis $v: loads $(ldd "$W/hiredis-$v/bin/d-hiredis" | awk '/libhiredis/ { print $3 }')"
            while read -r _l; do
                record hiredis "${_l% *}" s lower "$v" "${_l##* }"
            done < "$W/hr.out"
        done
    done
}
