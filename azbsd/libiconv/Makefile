# azbsd/libiconv: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libiconv
PORTVERSION=	1.18
CATEGORIES=	azbsd converters
PKGNAMEPREFIX=	azbsd-

COMMENT=	libiconv of /usr/local/azbsd (shared; converters/libiconv)
WWW=		https://github.com/azsupport/ports

LICENSE=	GPLv3

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		libiconv
AZBSD_LIB_PORT=	converters/libiconv
AZBSD_LIB_CONF=	lib libiconv converters/libiconv static,shared
AZBSD_LIB_NEEDS=
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	converters/libiconv

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
