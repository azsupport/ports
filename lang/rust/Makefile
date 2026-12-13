# lang/rust of azsupport/ports: the official port (Mk/azbsd-official.mk), Rust 1.99.1 for
# the servers (aZ, 20.11.2026: «наш порт»): the native extensions of gems written in
# Rust (rb_sys) are built with its cargo there, with the libclang of devel/llvm23 for
# bindgen. Options: LTO on (aZ, 20.11.2026: «да»: ThinLTO of rustc and of its LLVM,
# lto="thin" and thin-lto=true of its config.toml: a faster compiler; the code it
# builds does not change by it); SOURCES (rust-src) and WASM (wasm32-unknown-unknown)
# off; DOCS off (tools/make.conf.in); GDB and PORT_LLVM off as in the official
# default: the LLVM of Rust's own sources. The builds of this tree take the official
# package as their build tool (AZBSD_TOOLS_OFFICIAL of tools/build.sh: YJIT of
# lang/ruby34, graphics/librsvg2-rust and the others), so this port builds nothing
# else again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	lang/rust
OPTIONS_SLAVE=	LTO
OPTIONS_EXCLUDE=	SOURCES WASM
# The liblzma of the build (the crate lzma-sys 0.1.20 with xz 5.2) with clock_gettime(),
# CLOCK_MONOTONIC and pthread_condattr_setclock() on FreeBSD, as the configure of xz
# finds them: its config.h has them on Solaris alone, and the fallback, gettimeofday(),
# is not declared with the _POSIX_C_SOURCE 199506L it sets, which clang 23 refuses (run
# 46360782396 of the branch llvm23; the clang of the base system took it as a warning
# and called an undeclared function); the vendored crates have no checksums after the
# post-patch of the official port
EXTRA_PATCHES+=	${.CURDIR}/files/patch-vendor_lzma-sys-0.1.20_config.h
# PIE for the programs of the LLVM of Rust (lib/rustlib/<host>/bin/rust-objcopy, its
# llvm-objcopy; tests/ports/hardening of azsupport/azsupport, 12.12.2026: EXEC): the port has
# USES=cmake:indirect, for which Mk/Features/pie.mk gives -DCMAKE_POSITION_INDEPENDENT_CODE
# alone (to CMAKE_ARGS, which this port does not use) and no -fPIE -fPIC and -pie, which it
# gives every other port; bootstrap gives the CFLAGS of the port and its LDFLAGS (the RELRO and
# BIND_NOW rust-objcopy had) to the cmake of LLVM, so here what pie.mk gives the others: the
# C and C++ of LLVM and of the crates PIC (LLVM is so already, LLVM_ENABLE_PIC), -pie at the
# link of its programs (a link with -shared, its libLLVM, leaves -pie out: the driver of clang
# on FreeBSD); rustc itself makes its programs PIE. CXXFLAGS is ${CFLAGS} (sys.mk).
CFLAGS+=	-fPIE -fPIC
LDFLAGS+=	-pie

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
