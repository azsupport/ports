#!/bin/sh
# tools/ubuntu/rust.sh - the Rust of lang/rust of this tree for the builds of tools/ubuntu (the
# embeddings of Manticore Search, tools/ubuntu/manticore.sh): rustc, cargo and rust-std of
# x86_64-unknown-linux-gnu built from the source lang/rust builds, at its version (aZ, 16.12.2026
# 08:13: «брать исходник руста у нас в src ... и вести ту же версию руста как на фрибсд»; 10:21: «ну
# стоковый бинарь в src ломает архитектуру»): rustc-<version>-src.tar.xz of the distinfo of the
# official port at the commit of azbsd/azbsd/files/deps.conf (Mk/azbsd-official.mk takes it so),
# from https://src.azbsd.com/rust/ (the distfiles of the FreeBSD builds) first, then from
# static.rust-lang.org, its SHA-256 and size those of the distinfo. Built once for a version: the
# release rust-<version>-x86_64-unknown-linux-gnu of this repository keeps its three files
# (.github/workflows/ubuntu.yml, target rust, input rust_release), tools/ubuntu/manticore.conf
# names them with their SHA-256.
#
# As lang/rust builds it (the official Makefile, with the options of lang/rust/Makefile of this
# tree), what of it applies on Linux:
#   - LTO on: lto = "thin" of rustc, thin-lto = true of its LLVM (its libLLVM shared:
#     link-shared defaults to thin-lto); SOURCES (rust-src), WASM (no target wasm32, no lld for
#     it, no clang of LLVM), DOCS, GDB and PORT_LLVM off: the LLVM of its own source, built
#     (download-ci-llvm false), the default targets of LLVM;
#   - the stage 2 compiler (build-stage 2), the vendored crates, the channel stable,
#     deny-warnings false, download-rustc false, remap-debuginfo, ninja, the dist files as xz
#     and no source tarball;
#   - cc, c++, ar and linker of the target: the clang of the system with lld, llvm-ar and
#     llvm-ranlib (thin-lto needs them, and bootstrap links LLVM with lld then: LLVM_ENABLE_LLD;
#     the port: clang23), and the flags of the port (its
#     CFLAGS as CFLAGS_<target> and CXXFLAGS_<target>, CFLAGS and CXXFLAGS empty; LDFLAGS: PIE,
#     RELRO, BIND_NOW), without -march: one toolchain builds the packages of both levels, and its
#     rust-std goes into them (x86-64, as the Rust Project builds it);
# and what is not as there, and why:
#   - built: rustc, rust-std and cargo, what tools/ubuntu takes (the port: also clippy, rustfmt,
#     rust-analyzer, rust-analysis, rustc-dev);
#   - the linker of the toolchain: that of the target on Linux (x86_64-unknown-linux-gnu: rust-lld
#     through cc, as the Rust Project builds it; the port on FreeBSD: default-linker clang23);
#   - the bootstrap compiler (stage0: src/stage0 of the source) is that of Linux, which x.py
#     fetches itself from static.rust-lang.org and checks against the SHA-256 of src/stage0
#     (aZ, 16.12.2026 10:21: not in src.azbsd.com; the port: those of FreeBSD in its distinfo);
#   - built on Ubuntu 22.04: the lowest glibc (2.35) of the systems of ubuntu.yml (Ubuntu 22.04
#     and 24.04, Debian 12 and 13), so that it runs on all of them.
#
# Usage (Ubuntu 22.04, amd64; the workflow .github/workflows/ubuntu.yml, target rust):
#   sh tools/ubuntu/rust.sh --tools    install the build tools (apt-get; as root)
#   sh tools/ubuntu/rust.sh            build: in AZSUPPORT_OUT rustc-, cargo- and
#                                      rust-std-<version>-x86_64-unknown-linux-gnu.tar.xz
#                                      with their .sha256, and rust-build.txt (what from what)
#
# Environment:
#   AZSUPPORT_WORK      the work directory (default /tmp/azsupport-rust): 40 GB or more free
#   AZSUPPORT_RESULTS   the results (default ubuntu-results/ of the current directory):
#                       summary.txt, rust.log, rust-build.txt, bootstrap.toml
#   AZSUPPORT_OUT       where the files go (default: the current directory)
#
# Exit status: 0 built, 1 a step failed or a check of the files, 2 usage.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

set -u
here="$(cd "$(dirname "$0")" && pwd)"
tree="$(cd "$here/../.." && pwd)"
deps_conf="$tree/azbsd/azbsd/files/deps.conf"
rust_port="$tree/lang/rust/Makefile"
triple=x86_64-unknown-linux-gnu
os_id="$(. /etc/os-release 2>/dev/null && echo "${ID:-}")"
os_ver="$(. /etc/os-release 2>/dev/null && echo "${VERSION_ID:-}")"
if [ "$os_id $os_ver" != "ubuntu 22.04" ]; then
    echo "ubuntu/rust: Ubuntu 22.04 (amd64), the lowest glibc of the systems of tools/ubuntu, not $(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-}")" >&2
    exit 2
fi

if [ "${1:-}" = "--tools" ]; then
    # build-essential (gcc, g++, make: what cc-rs and the build scripts of the crates take for
    # the build machine), clang, lld and llvm (llvm-ar, llvm-ranlib) of the system for the
    # target (thin-lto), cmake and ninja (LLVM), python3 (x.py), pkg-config, OpenSSL and zlib
    # (cargo), curl, xz-utils and ca-certificates (the source, the stage0 of x.py), file
    pkgs="build-essential clang lld llvm cmake ninja-build python3 pkg-config libssl-dev zlib1g-dev curl ca-certificates xz-utils file"
    export DEBIAN_FRONTEND=noninteractive
    # shellcheck disable=SC2086
    apt-get update -q && apt-get install -y -q --no-install-recommends $pkgs
    rc=$?
    for t in $pkgs; do dpkg -s "$t" > /dev/null 2>&1 || echo "ubuntu/rust: package $t is not installed"; done
    exit $rc
fi
[ $# -eq 0 ] || { echo "usage: sh tools/ubuntu/rust.sh [--tools]" >&2; exit 2; }
for f in "$deps_conf" "$rust_port"; do
    [ -f "$f" ] || { echo "ubuntu/rust: no $f" >&2; exit 2; }
done

work="${AZSUPPORT_WORK:-/tmp/azsupport-rust}"
res="${AZSUPPORT_RESULTS:-$(pwd)/ubuntu-results}"
out="${AZSUPPORT_OUT:-$(pwd)}"
ncpu="$(nproc 2>/dev/null || echo 2)"
mkdir -p "$work" "$res" "$out" || exit 1
: > "$res/summary.txt"
say() { printf '[ubuntu/rust %s] %s\n' "$(date '+%H:%M:%S')" "$*"; }
fail() { echo "$*" >> "$res/summary.txt"; cat "$res/summary.txt"; exit 1; }
copyright="© [aZBSD.com](https://azbsd.com), [aZsupport.com](https://azsupport.com)"

# --- lang/rust of this tree: the official port at the commit of deps.conf, with our options ---
# the options this script builds with (above): a change of them in lang/rust/Makefile is to be
# brought here first
grep -q '^AZBSD_OFFICIAL=[[:space:]]*lang/rust$' "$rust_port" &&
    grep -q '^OPTIONS_SLAVE=[[:space:]]*LTO$' "$rust_port" &&
    grep -q '^OPTIONS_EXCLUDE=[[:space:]]*SOURCES WASM$' "$rust_port" ||
    fail "port     FAIL  lang/rust/Makefile is not the official port with LTO on and SOURCES and WASM off, as this script builds it: review tools/ubuntu/rust.sh"
hv="$(sed -n 's/^#.* Rust \([0-9]*\.[0-9]*\.[0-9]*\) .*/\1/p' "$rust_port" | head -n 1)"
pin="$(awk '$1 == "ports" { print $2; exit }' "$deps_conf")"
[ -n "$pin" ] || fail "port     FAIL  no line ports in ${deps_conf#"$tree/"}"
raw="https://raw.githubusercontent.com/freebsd/freebsd-ports/$pin/lang/rust"
omk="$(curl -fsSL --connect-timeout 30 --max-time 120 --retry 3 "$raw/Makefile")" ||
    fail "port     FAIL  no Makefile of lang/rust at $pin (raw.githubusercontent.com)"
odi="$(curl -fsSL --connect-timeout 30 --max-time 120 --retry 3 "$raw/distinfo")" ||
    fail "port     FAIL  no distinfo of lang/rust at $pin (raw.githubusercontent.com)"
ver="$(printf '%s\n' "$omk" | sed -n 's/^PORTVERSION?*=[[:space:]]*//p' | head -n 1)"
[ -n "$ver" ] || fail "port     FAIL  no PORTVERSION in the Makefile of lang/rust at $pin"
[ "$ver" = "$hv" ] ||
    fail "port     FAIL  lang/rust at $pin is $ver, the head of lang/rust/Makefile of this tree says ${hv:-none} (tools/ubuntu/manticore.sh takes that one)"
src="rustc-$ver-src.tar.xz"
sha="$(printf '%s\n' "$odi" | sed -n "s|^SHA256 (rust/$src) = \([0-9a-f]*\)$|\1|p")"
size="$(printf '%s\n' "$odi" | sed -n "s|^SIZE (rust/$src) = \([0-9]*\)$|\1|p")"
[ -n "$sha" ] && [ -n "$size" ] || fail "port     FAIL  no SHA256 and SIZE of rust/$src in the distinfo of lang/rust at $pin"
printf 'port     OK    lang/rust %s at freebsd-ports %s: %s, sha256 %s, %s bytes\n' "$ver" "$pin" "$src" "$sha" "$size" >> "$res/summary.txt"

# --- the source: src.azbsd.com first, then the Rust Project --------------------------------
f="$work/$src"
if [ ! -f "$f" ] || [ "$(sha256sum "$f" | cut -d ' ' -f 1)" != "$sha" ]; then
    rm -f "$f"
    for try in 1 2 3; do
        for u in "https://src.azbsd.com/rust/$src" "https://static.rust-lang.org/dist/$src"; do
            if curl -fsSL --connect-timeout 30 --max-time 1800 -o "$f.part" "$u"; then mv "$f.part" "$f"; got="$u"; break 2; fi
            say "$src: $u failed (try $try of 3)"
            rm -f "$f.part"
        done
        [ "$try" = 3 ] || sleep $((try * 15))
    done
    [ -f "$f" ] || fail "source   FAIL  no address gave $src"
else
    got="$f (there already)"
fi
h="$(sha256sum "$f" | cut -d ' ' -f 1)"; s="$(stat -c %s "$f")"
[ "$h" = "$sha" ] && [ "$s" = "$size" ] || fail "source   FAIL  $src: sha256 $h, $s bytes, not $sha, $size of the distinfo"
printf 'source   OK    %s from %s\n' "$src" "$got" >> "$res/summary.txt"
S="$work/rustc-$ver-src"
rm -rf "$S" "$work/_build" "$work/prefix"
tar -xJf "$f" -C "$work" --no-same-owner || fail "source   FAIL  $src does not extract"
[ "$(cat "$S/src/version" 2>/dev/null)" = "$ver" ] || fail "source   FAIL  src/version of $src is not $ver"

# --- the stage0 of the source (x.py fetches it from static.rust-lang.org, checks its sums) ---
s0d="$(sed -n 's/^compiler_date=//p' "$S/src/stage0")"
s0v="$(sed -n 's/^compiler_version=//p' "$S/src/stage0")"
s0="$(grep -E "^dist/$s0d/(rustc|cargo|rust-std)-$s0v-$triple\.tar\.xz=" "$S/src/stage0")"
[ -n "$s0d" ] && [ -n "$s0v" ] && [ "$(printf '%s\n' "$s0" | grep -c .)" = 3 ] ||
    fail "stage0   FAIL  src/stage0 has no rustc, cargo and rust-std $s0v of $triple"
printf 'stage0   OK    Rust %s of %s (src/stage0: x.py fetches it from static.rust-lang.org, its SHA-256 checked)\n' "$s0v" "$s0d" >> "$res/summary.txt"

# --- bootstrap.toml, the environment of the compilers ---------------------------------------
cf="-O3 -pipe -fno-strict-aliasing -fno-delete-null-pointer-checks -Wformat -Wformat-security -D_FORTIFY_SOURCE=2 -fPIE -fPIC -fstack-protector-strong -fstack-clash-protection"
lf="-Wl,-z,now -pie -Wl,-z,relro"
cat > "$S/bootstrap.toml" << EOF
# tools/ubuntu/rust.sh: lang/rust of azsupport/ports at freebsd-ports $pin, its options that
# apply on Linux (LTO on; SOURCES, WASM, DOCS, GDB, PORT_LLVM off)
change-id = "ignore"
[build]
build-dir = "$work/_build"
build-stage = 2
doc-stage = 2
test-stage = 2
vendor = true
extended = true
python = "python3"
docs = false
target = ["$triple"]
tools = ["cargo"]
ccache = false
[rust]
channel = "stable"
deny-warnings = false
download-rustc = false
lto = "thin"
# the lld of the system links rustc and its crates (-fuse-ld=lld): the rlibs of lto = "thin" carry
# LLVM bitcode, which the GNU ld of Linux does not read («file format not recognized», run
# 49766767307); on FreeBSD the default linker is lld already. bootstrap-override-lld: the name of
# use-lld in the bootstrap of this version (run 49814370037: «unknown field `use-lld`»)
bootstrap-override-lld = "external"
remap-debuginfo = true
[llvm]
download-ci-llvm = false
thin-lto = true
ninja = true
[target.$triple]
cc = "$(command -v clang)"
cxx = "$(command -v clang++)"
ar = "$(command -v llvm-ar)"
ranlib = "$(command -v llvm-ranlib)"
linker = "$(command -v clang)"
[dist]
compression-formats = ["xz"]
src-tarball = false
EOF
cp "$S/bootstrap.toml" "$res/bootstrap.toml"
tv="$(echo "$triple" | tr '-' '_')"
set -- env CFLAGS= CXXFLAGS= "CFLAGS_$tv=$cf" "CXXFLAGS_$tv=$cf" "LDFLAGS=$lf" RUST_BACKTRACE=1 \
    LIBGIT2_NO_PKG_CONFIG=1 LIBCURL_NO_PKG_CONFIG=1 python3 x.py
cpu_model="$(sed -n 's/^model name[[:space:]]*: //p' /proc/cpuinfo | head -n 1)"
{
    printf 'system   %s, %s; %s (%s cores), %s\n' "$(. /etc/os-release && echo "$PRETTY_NAME")" "$(ldd --version 2>/dev/null | sed -n 1p)" \
        "${cpu_model:-?}" "$ncpu" "$(free -g | awk '/^Mem:/ { print $2 " GB" }')"
    printf 'tools    %s; %s; %s; cmake %s; ninja %s; %s\n' "$(clang --version | head -n 1)" "$(ld.lld --version | head -n 1)" \
        "$(gcc --version | head -n 1)" "$(cmake --version | head -n 1 | awk '{ print $3 }')" "$(ninja --version)" "$(python3 -V)"
    printf 'disk     %s free in %s\n' "$(df -h "$work" | awk 'NR == 2 { print $4 }')" "$work"
} >> "$res/summary.txt"

# --- x.py: the plan first (a mistake of the configuration in minutes), then the build ------
say "x.py dist rustc rust-std cargo --dry-run"
t0=$(date +%s)
if ! (cd "$S" && "$@" dist rustc rust-std cargo --dry-run --jobs "$ncpu") > "$res/rust-dry-run.log" 2>&1; then
    tail -n 40 "$res/rust-dry-run.log"
    fail "dry-run  FAIL  $(( $(date +%s) - t0 ))s (rust-dry-run.log)"
fi
printf 'dry-run  OK    %5ss\n' "$(( $(date +%s) - t0 ))" >> "$res/summary.txt"
say "x.py dist rustc rust-std cargo --jobs $ncpu"
t0=$(date +%s)
# the log of the job: the steps of x.py, the links of LLVM, an error with the lines after it
(cd "$S" && "$@" dist rustc rust-std cargo --jobs "$ncpu") 2>&1 | tee "$res/rust.log" |
    awk '/CMake Error|panicked at|^error/ { n = 25 } n > 0 { print; n--; fflush(); next }
        /^(Building|Assembling|Dist|Copying|Uplifting|Build completed|Finished)|\[[0-9]+\/[0-9]+\] Linking/ { print; fflush() }' || :
d="$work/_build/dist"
for c in rustc rust-std cargo; do
    [ -f "$d/$c-$ver-$triple.tar.xz" ] || {
        {
            echo "== the errors of rust.log"
            grep -n -E "error(\[E[0-9]+\])?:|FAILED:|Error [0-9]+|CMake Error|panicked at|No space|Killed|not found|does not support" "$res/rust.log" | head -n 40
            echo "== after the first error of CMake or the panic"
            sed -n "/CMake Error\|panicked at/,+25p" "$res/rust.log" | head -n 60
            echo "== the end of rust.log"
            tail -n 30 "$res/rust.log"
        } > "$res/rust.tail"
        cat "$res/rust.tail"
        fail "build    FAIL  $(( $(date +%s) - t0 ))s: no $c-$ver-$triple.tar.xz (rust.log, rust.tail)"
    }
done
printf 'build    OK    %5ss (x.py dist, %s jobs)\n' "$(( $(date +%s) - t0 ))" "$ncpu" >> "$res/summary.txt"

# --- the files, installed as tools/ubuntu/manticore.sh installs them, and checked -----------
P="$work/prefix"
mkdir -p "$P" "$work/inst"
for c in rustc rust-std cargo; do
    a="$c-$ver-$triple.tar.xz"
    cp "$d/$a" "$out/$a" && (cd "$out" && sha256sum "$a" > "$a.sha256") || fail "files    FAIL  $a into $out"
    rm -rf "$work/inst/$c" && mkdir -p "$work/inst/$c" &&
        tar -xJf "$out/$a" -C "$work/inst/$c" --strip-components=1 --no-same-owner &&
        (cd "$work/inst/$c" && bash install.sh --prefix="$P" --disable-ldconfig > /dev/null) ||
        fail "files    FAIL  $a: install.sh"
    printf 'file     %s, %s KB, sha256 %s\n' "$a" "$(du -k "$out/$a" | cut -f 1)" "$(cut -d ' ' -f 1 "$out/$a.sha256")" >> "$res/summary.txt"
done
rv="$("$P/bin/rustc" -vV 2>&1)"; cv="$("$P/bin/cargo" -V 2>&1)"
[ "$(printf '%s\n' "$rv" | sed -n 's/^release: //p')" = "$ver" ] && [ "$(printf '%s\n' "$rv" | sed -n 's/^host: //p')" = "$triple" ] ||
    fail "check    FAIL  rustc -vV: $(printf '%s\n' "$rv" | tr '\n' ' ')"
# a crate built by cargo, offline, for the lower level of the packages, run
mkdir -p "$work/hello/src" &&
    printf '[package]\nname = "hello"\nversion = "0.1.0"\nedition = "2021"\n[profile.release]\nopt-level = 3\n' > "$work/hello/Cargo.toml" &&
    printf 'fn main() {\n    let v: u64 = (1..=10u64).map(|x| x * x).sum();\n    println!("rust of azbsd: {}", v);\n}\n' > "$work/hello/src/main.rs" ||
    fail "check    FAIL  the crate"
o_="$(cd "$work/hello" && PATH="$P/bin:$PATH" CARGO_HOME="$work/cargo-home" RUSTFLAGS="-C target-cpu=x86-64-v2" \
    cargo build --release --offline -q 2>&1 && ./target/release/hello 2>&1)"
[ "$o_" = "rust of azbsd: 385" ] || fail "check    FAIL  a crate by cargo: $o_"
# the glibc of the programs and libraries of the toolchain: none above that of Ubuntu 22.04
gl="$(find "$P/bin" "$P/lib" -type f \( -perm -u+x -o -name '*.so*' \) -exec sh -c 'file -b "$1" | grep -q ELF && objdump -T "$1"' _ {} \; 2>/dev/null |
    grep -o 'GLIBC_[0-9][0-9.]*' | sort -u -V | tail -n 1)"
printf 'check    OK    %s; %s; a crate by cargo (-C target-cpu=x86-64-v2): "%s"; the highest glibc it needs: %s\n' \
    "$(printf '%s\n' "$rv" | head -n 1)" "$cv" "$o_" "${gl:-none}" >> "$res/summary.txt"
case "$gl" in GLIBC_2.[0-9] | GLIBC_2.[0-2][0-9] | GLIBC_2.3[0-5] | GLIBC_2.3[0-5].*) ;; *) fail "check    FAIL  the toolchain needs $gl, above 2.35 of Ubuntu 22.04" ;; esac

# --- rust-build.txt: what from what ---------------------------------------------------------
{
    echo "Rust $ver of lang/rust of azsupport/ports for Linux ($triple), the toolchain of tools/ubuntu"
    echo "(tools/ubuntu/rust.sh), built $(date -u '+%Y-%m-%d %H:%M UTC')"
    echo "commit: $(git -C "$tree" rev-parse HEAD 2>/dev/null || echo unknown) of https://github.com/azsupport/ports"
    echo "lang/rust: the official port at freebsd-ports $pin, its source $src (sha256 $sha, $size bytes)"
    echo "from $got"
    echo "stage0 (x.py, from static.rust-lang.org, the SHA-256 of src/stage0):"
    printf '%s\n' "$s0" | sed 's/^/  /'
    echo "CFLAGS_$tv and CXXFLAGS_$tv: $cf"
    echo "LDFLAGS: $lf"
    echo "bootstrap.toml:"
    sed 's/^/  /' "$S/bootstrap.toml"
    echo "the build:"
    sed 's/^/  /' "$res/summary.txt"
    echo
    echo "$copyright"
} > "$res/rust-build.txt"
cp "$res/rust-build.txt" "$out/rust-build.txt"
cat "$res/summary.txt"
exit 0
