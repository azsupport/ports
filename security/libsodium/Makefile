# security/libsodium of azsupport/ports: the shared library libsodium of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libsodium
PORTVERSION=	1.0.22
CATEGORIES=	security

COMMENT=	Library to build higher-level cryptographic tools (of azsupport/ports)
WWW=		https://github.com/jedisct1/libsodium/ \
		https://github.com/azsupport/ports

LICENSE=	ISCL

AZBSD_LIB=		libsodium
AZBSD_LIB_PORT=	security/libsodium
AZBSD_LIB_CONF=	lib libsodium security/libsodium static,shared
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	security/libsodium

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
