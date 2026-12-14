# graphics/webp of azsupport/ports: the shared library webp of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	webp
PORTVERSION=	1.6.0
CATEGORIES=	graphics

COMMENT=	Google WebP image format conversion tool (of azsupport/ports)
WWW=		https://developers.google.com/speed/webp \
		https://github.com/azsupport/ports

LICENSE=	BSD3CLAUSE

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		webp
AZBSD_LIB_PORT=	graphics/webp
AZBSD_LIB_CONF=	lib webp graphics/webp static,shared
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	graphics/webp

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
