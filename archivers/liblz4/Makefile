# archivers/liblz4 of azsupport/ports: the official port (Mk/azsupport-official.mk), LZ4 1.11.1, the shared
# liblz4 of our packages in the place of the one of the package azsupport (aZ, 12.12.2026 23:10: «выносим в
# отдельный порт», so that the zstd program of archivers/zstd, which security/openssl takes, has .lz4 with no
# cycle through azsupport). The liblz4.a of the static tree of azsupport stays there (PHP built on a server,
# as for brotli and zstd). Its library in ${LOCALBASE}/lib with the hints of ldconfig: no run path. Built by
# the cc of the base system (AZSUPPORT_CLANG=base, Mk/bsd.overlay.mk), the clang 19 of FreeBSD 15.1, as the
# liblz4 of azsupport had it (aZ, 27.11.2026 08:43: zstd and lz4 by the base clang; the decompression of lz4
# 2-3 % slower with clang 23 and GCC 16, prog-bench run 45894859965; docs/compiler-choice/decision.md of
# azsupport/azsupport, rule 3), with the flags and protections of the ports of this tree; with its program
# lz4 and its manual pages, as the official package (the shared liblz4 of azsupport had no program).
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZSUPPORT_OFFICIAL=	archivers/liblz4
AZSUPPORT_CLANG=	base

.include "${.CURDIR:H:H}/Mk/azsupport-official.mk"
