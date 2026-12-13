# azbsd/libxml2: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libxml2
PORTVERSION=	2.15.4
CATEGORIES=	azbsd textproc
PKGNAMEPREFIX=	azbsd-

COMMENT=	libxml2 of /usr/local/azbsd (shared; textproc/libxml2)
WWW=		https://github.com/azsupport/ports

LICENSE=	MIT

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		libxml2
AZBSD_LIB_PORT=	textproc/libxml2
AZBSD_LIB_CONF=	lib libxml2 textproc/libxml2 static,shared; needs libxml2 libiconv
AZBSD_LIB_NEEDS=	libiconv
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	textproc/libxml2

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
