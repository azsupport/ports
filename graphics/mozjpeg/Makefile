# graphics/mozjpeg of azsupport/ports: the shared library mozjpeg of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	mozjpeg
PORTVERSION=	4.1.5
CATEGORIES=	graphics

COMMENT=	Improved JPEG encoder by Mozilla (of azsupport/ports)
WWW=		https://github.com/mozilla/mozjpeg \
		https://github.com/azsupport/ports

LICENSE=	BSD3CLAUSE

CONFLICTS_INSTALL=	jpeg-turbo

AZBSD_LIB=		mozjpeg
AZBSD_LIB_PORT=	graphics/mozjpeg
AZBSD_LIB_CONF=	lib mozjpeg graphics/mozjpeg static,shared
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	graphics/mozjpeg

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
