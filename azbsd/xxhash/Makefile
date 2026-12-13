# azbsd/xxhash: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	xxhash
PORTVERSION=	0.8.4
CATEGORIES=	azbsd devel
PKGNAMEPREFIX=	azbsd-

COMMENT=	xxhash of /usr/local/azbsd (shared; devel/xxhash)
WWW=		https://github.com/azsupport/ports

LICENSE=	BSD2CLAUSE

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		xxhash
AZBSD_LIB_PORT=	devel/xxhash
AZBSD_LIB_CONF=	lib xxhash devel/xxhash shared
AZBSD_LIB_NEEDS=
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	devel/xxhash

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
