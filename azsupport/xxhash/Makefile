# azsupport/xxhash: made by tools/azsupport-lib-ports.sh from its lines of
# azsupport/azsupport/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	xxhash
PORTVERSION=	0.8.4
CATEGORIES=	azsupport devel
PKGNAMEPREFIX=	azsupport-

COMMENT=	xxhash of /usr/local/azsupport (shared; devel/xxhash)
WWW=		https://github.com/azsupport/ports

LICENSE=	BSD2CLAUSE

BUILD_DEPENDS=	gcc16:lang/gcc16
AZSUPPORT_LIB_CC=	gcc16

AZSUPPORT_LIB=		xxhash
AZSUPPORT_LIB_PORT=	devel/xxhash
AZSUPPORT_LIB_CONF=	lib xxhash devel/xxhash shared
AZSUPPORT_LIB_NEEDS=
AZSUPPORT_LIB_FILES=
AZSUPPORT_HASH_OFFICIAL=	devel/xxhash

.include "${.CURDIR:H}/azsupport/Makefile.lib"
.include <bsd.port.mk>
