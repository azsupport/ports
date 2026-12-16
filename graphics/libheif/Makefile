# graphics/libheif of azsupport/ports: the shared library libheif of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libheif
PORTVERSION=	1.23.7
CATEGORIES=	graphics

COMMENT=	ISO/IEC 23008-12:2017 HEIF file format de- and encoder (of azsupport/ports)
WWW=		https://github.com/strukturag/libheif \
		https://github.com/azsupport/ports

LICENSE=	LGPL3+

LIB_DEPENDS=	libSvtAv1Enc.so:multimedia/svt-av1 \
		libdav1d.so:multimedia/dav1d \
		libde265.so:multimedia/libde265

AZBSD_LIB=		libheif
AZBSD_LIB_PORT=	graphics/libheif
AZBSD_LIB_CONF=	lib libheif graphics/libheif static,shared; needs libheif dav1d libde265 svtav1
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	graphics/libheif

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
