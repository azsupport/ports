# security/libmcrypt of azsupport/ports: the shared library libmcrypt of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libmcrypt
PORTVERSION=	2.5.8
CATEGORIES=	security

COMMENT=	Multi-cipher cryptographic library (used in PHP) (of azsupport/ports)
WWW=		https://mcrypt.sourceforge.net/ \
		https://github.com/azsupport/ports

LICENSE=	LGPL21+

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		libmcrypt
AZBSD_LIB_PORT=	security/libmcrypt
AZBSD_LIB_CONF=	lib libmcrypt security/libmcrypt static,shared
AZBSD_LIB_FILES=	deps/libmcrypt-2.5.8.patch
AZBSD_HASH_OFFICIAL=	security/libmcrypt

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
