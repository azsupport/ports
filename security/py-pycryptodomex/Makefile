# security/py-pycryptodomex of azsupport/ports: the official port (Mk/azbsd-official.mk),
# PyCryptodome 3.24.1 as the package Cryptodome (AES-128 of HLS and other data), the
# package py312-pycryptodomex of our lang/python312, which www/yt-dlp runs with (aZ,
# 26.11.2026 13:09: «Делаем его самодостаточным — лишние зависимости убираем, нужные
# собираем у нас.»). Its C code is its own, no library of other ports.
# The official security/py-pycryptodomex is a slave port that names its master by
# ${.CURDIR}/../py-pycryptodome, a directory this tree does not have: this Makefile sets
# what the slave sets (PORTNAME, CONFLICTS_INSTALL, its distinfo, NAMESPACE), over the
# master security/py-pycryptodome as AZBSD_OFFICIAL.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	security/py-pycryptodome
PORTNAME=	pycryptodomex
CONFLICTS_INSTALL=
DISTINFO_FILE=	${PORTSDIR:U/usr/ports}/security/py-pycryptodomex/distinfo
NAMESPACE=	Cryptodome
# the message of the official port, with the line of aZsupport.com: pkg-message here
# (identical but for that line); a file of run time only, not in the hash of the ports
# that need this one to build (www/yt-dlp; tools/build.sh)
PKGMESSAGE=	${.CURDIR}/pkg-message
AZBSD_HASH_NOT_FOR_DEPENDENTS=	${.CURDIR}/pkg-message

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
