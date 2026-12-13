# archivers/brotli of azsupport/ports: the official port (Mk/azbsd-official.mk), Brotli 1.2.1, the
# release of the bundled curl of azbsd (azbsd/azbsd/files/curl-deps.conf), the shared
# libbrotlicommon, libbrotlidec and libbrotlienc of our packages in the place of those of the package
# azbsd (aZ, 12.12.2026 20:04: brotli and zstd ports of their own, «да, выноси в порты», so that
# security/openssl, which the libraries of azbsd are to link, takes them with no cycle). The static ones
# of the static tree of azbsd stay there (PHP built on a server). Its libraries in ${LOCALBASE}/lib with
# the hints of ldconfig: no run path. Built as it is, with the clang 23 of the ports (brotli is level with
# clang 19 and GCC 16: docs/compiler-choice/decision.md of azsupport/azsupport) and the flags and
# protections of the ports of this tree; with its program brotli and its manual pages, as the official
# package (the shared brotli of azbsd had no program).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	archivers/brotli

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
