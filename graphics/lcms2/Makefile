# graphics/lcms2 of azsupport/ports: the shared library lcms2 of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	lcms2
PORTVERSION=	2.20
CATEGORIES=	graphics

COMMENT=	Accurate, fast, and small-footprint color management engine (of azsupport/ports)
WWW=		https://www.littlecms.com/ \
		https://github.com/mm2/Little-CMS \
		https://github.com/azsupport/ports

LICENSE=	MIT

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		lcms2
AZBSD_LIB_PORT=	graphics/lcms2
AZBSD_LIB_CONF=	lib lcms2 graphics/lcms2 static,shared
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	graphics/lcms2

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
