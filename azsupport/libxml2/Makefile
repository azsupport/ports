# azsupport/libxml2: made by tools/azsupport-lib-ports.sh from its lines of
# azsupport/azsupport/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libxml2
PORTVERSION=	2.15.4
CATEGORIES=	azsupport textproc
PKGNAMEPREFIX=	azsupport-

COMMENT=	libxml2 of /usr/local/azsupport (shared; textproc/libxml2)
WWW=		https://github.com/azsupport/ports

LICENSE=	MIT

BUILD_DEPENDS=	gcc16:lang/gcc16
AZSUPPORT_LIB_CC=	gcc16

AZSUPPORT_LIB=		libxml2
AZSUPPORT_LIB_PORT=	textproc/libxml2
AZSUPPORT_LIB_CONF=	lib libxml2 textproc/libxml2 static,shared; needs libxml2 libiconv
AZSUPPORT_LIB_NEEDS=	libiconv
AZSUPPORT_LIB_FILES=
AZSUPPORT_HASH_OFFICIAL=	textproc/libxml2

.include "${.CURDIR:H}/azsupport/Makefile.lib"
.include <bsd.port.mk>
