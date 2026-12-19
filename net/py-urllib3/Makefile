# net/py-urllib3 of azsupport/ports: the official port as it is (Mk/azbsd-official.mk),
# urllib3 2.8.1 (the official 2.8.0 ahead: CVE-2026-141412, -141413, -141414 of its security
# release of 15.12.2026; -141415 needs brotlicffi, not in our tree), the package py312-urllib3
# of our lang/python312, which www/yt-dlp and
# www/py-requests run with (aZ, 26.11.2026 13:09: «Делаем его самодостаточным — лишние
# зависимости убираем, нужные собираем у нас.»): SOCKS on (the default: PySocks of
# net/py-pysocks); BROTLI, H2 and ZSTD off (the defaults: yt-dlp decodes brotli with
# archivers/py-brotli itself).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net/py-urllib3
# the message of the official port, with the line of aZsupport.com: files/ here
# (identical but for that line); a file of run time only, not in the hash of the ports
# that need this one to build (www/yt-dlp; tools/build.sh)
FILESDIR=	${.CURDIR}/files
AZBSD_HASH_NOT_FOR_DEPENDENTS=	${.CURDIR}/files/pkg-message.in

# 2.8.1 before the pin: ahead of the official port (2.8.0 on main c0e7c34775, 2026-12-19), the distinfo of ours;
# a pin with 2.8.1 or newer brings them by itself, then these lines go
.MAKEFLAGS:	PORTVERSION=2.8.1
DISTINFO_FILE=	${.CURDIR}/distinfo
.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
