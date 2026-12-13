# azbsd/gd: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	gd
PORTVERSION=	2.3.3
CATEGORIES=	azbsd graphics
PKGNAMEPREFIX=	azbsd-

COMMENT=	gd of /usr/local/azbsd (shared; graphics/gd)
WWW=		https://github.com/azsupport/ports

LICENSE=	MIT

LIB_DEPENDS=	libimagequant.so:graphics/libimagequant

AZBSD_LIB=		gd
AZBSD_LIB_PORT=	graphics/gd
AZBSD_LIB_CONF=	lib gd graphics/gd static,shared; needs gd freetype2 libiconv mozjpeg png webp
AZBSD_LIB_NEEDS=	freetype2 libiconv mozjpeg png webp
AZBSD_LIB_FILES=	deps/gd-2.3.3.patch
AZBSD_HASH_OFFICIAL=	graphics/gd

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
