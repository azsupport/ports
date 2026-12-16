# archivers/brotli of azsupport/ports: the official port (Mk/azbsd-official.mk), Brotli 1.2.1, the
# release of the bundled curl of azbsd (azbsd/azbsd/files/curl-deps.conf), the shared
# libbrotlicommon, libbrotlidec and libbrotlienc of our packages in the place of those of the package
# azbsd (aZ, 12.12.2026 20:04: brotli and zstd ports of their own, «да, выноси в порты», so that
# security/openssl, which the libraries of azbsd are to link, takes them with no cycle). The static ones
# of the static tree of azbsd stay there (PHP built on a server). Its libraries in ${LOCALBASE}/lib with
# the hints of ldconfig: no run path. Built as it is, with the clang 23 of the ports (brotli is level with
# clang 19 and GCC 16: docs/compiler-choice/decision.md of azsupport/azsupport) and the flags and
# protections of the ports of this tree; with its program brotli and its manual pages, as the official
# package (the shared brotli of azbsd had no program). The official option STATIC on (aZ, 14.12.2026 03:28,
# ports/research/261214-pkg-openssl-libarchive.md of azsupport/azsupport): libbrotlicommon.a, libbrotlidec.a and
# libbrotlienc.a in the package too (PIC: the CFLAGS below), for ports-mgmt/pkg, which links the static
# libcrypto.a of security/openssl-static and, under it, these (the certificate compression of OpenSSL) into pkg,
# pkg-static and libpkg.so.4; no port links them otherwise (the shared libraries stay those of the packages).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	archivers/brotli
OPTIONS_SLAVE=	STATIC

# PIE for the program brotli (tests/ports/hardening of azsupport/azsupport, the check 49138134608 of
# 13.12.2026: a new file without pie), as devel/pcre2 and devel/yajl: Mk/Features/pie.mk gives a cmake
# port -DCMAKE_POSITION_INDEPENDENT_CODE alone, and CMake links a program with -pie only after
# check_pie_supported() under the policy CMP0083 (the CMakeLists.txt of brotli sets
# POSITION_INDEPENDENT_CODE for its libraries only); -pie of a link with -shared is left out by the
# driver of clang, so the libraries stay as they were. tools/hardening-check.sh lists in the log what
# lacks a protection (a warning only)
CFLAGS+=	-fPIE -fPIC
LDFLAGS+=	-pie

post-install:
	@${SETENV} HARDENING_CHECK_WARN=yes ${SH} ${.CURDIR:H:H}/tools/hardening-check.sh ${STAGEDIR}${PREFIX}/bin ${STAGEDIR}${PREFIX}/lib

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
