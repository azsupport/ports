# security/libargon2 of azsupport/ports: the shared library argon2 of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libargon2
PORTVERSION=	20190702
CATEGORIES=	security devel

COMMENT=	Memory hard password hashing program and library (of azsupport/ports)
WWW=		https://github.com/P-H-C/phc-winner-argon2 \
		https://github.com/azsupport/ports

LICENSE=	CC0-1.0

AZBSD_LIB=		argon2
AZBSD_LIB_PORT=	security/libargon2
AZBSD_LIB_CONF=	lib argon2 security/libargon2 static,shared
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	security/libargon2

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
