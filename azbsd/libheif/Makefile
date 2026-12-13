# azbsd/libheif: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libheif
PORTVERSION=	1.23.7
CATEGORIES=	azbsd graphics
PKGNAMEPREFIX=	azbsd-

COMMENT=	libheif of /usr/local/azbsd (shared; graphics/libheif)
WWW=		https://github.com/azsupport/ports

LICENSE=	LGPL3+

AZBSD_LIB=		libheif
AZBSD_LIB_PORT=	graphics/libheif
AZBSD_LIB_CONF=	lib libheif graphics/libheif static,shared; needs libheif dav1d libde265 svtav1
AZBSD_LIB_NEEDS=	dav1d libde265 svtav1
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	graphics/libheif

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
