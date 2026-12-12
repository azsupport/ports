# azsupport/libiconv: made by tools/azsupport-lib-ports.sh from its lines of
# azsupport/azsupport/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libiconv
PORTVERSION=	1.18
CATEGORIES=	azsupport converters
PKGNAMEPREFIX=	azsupport-

COMMENT=	libiconv of /usr/local/azsupport (shared; converters/libiconv)
WWW=		https://github.com/azsupport/ports

LICENSE=	GPLv3

BUILD_DEPENDS=	gcc16:lang/gcc16
AZSUPPORT_LIB_CC=	gcc16

AZSUPPORT_LIB=		libiconv
AZSUPPORT_LIB_PORT=	converters/libiconv
AZSUPPORT_LIB_CONF=	lib libiconv converters/libiconv static,shared
AZSUPPORT_LIB_NEEDS=
AZSUPPORT_LIB_FILES=
AZSUPPORT_HASH_OFFICIAL=	converters/libiconv

.include "${.CURDIR:H}/azsupport/Makefile.lib"
.include <bsd.port.mk>
