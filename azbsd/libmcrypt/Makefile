# azbsd/libmcrypt: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libmcrypt
PORTVERSION=	2.5.8
CATEGORIES=	azbsd security
PKGNAMEPREFIX=	azbsd-

COMMENT=	libmcrypt of /usr/local/azbsd (shared; security/libmcrypt)
WWW=		https://github.com/azsupport/ports

LICENSE=	LGPL21+

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		libmcrypt
AZBSD_LIB_PORT=	security/libmcrypt
AZBSD_LIB_CONF=	lib libmcrypt security/libmcrypt static,shared
AZBSD_LIB_NEEDS=
AZBSD_LIB_FILES=	deps/libmcrypt-2.5.8.patch
AZBSD_HASH_OFFICIAL=	security/libmcrypt

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
