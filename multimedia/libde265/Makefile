# multimedia/libde265 of azsupport/ports: the shared library libde265 of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libde265
PORTVERSION=	1.1.3
CATEGORIES=	multimedia
MASTER_SITES=	https://github.com/strukturag/libde265/releases/download/v1.1.3/:take
DISTFILES=	libde265-1.1.3.tar.gz:take

COMMENT=	Open source h.265 video codec (of azsupport/ports)
WWW=		https://www.libde265.org \
		https://github.com/azsupport/ports

LICENSE=	LGPL3

AZBSD_LIB=		libde265
AZBSD_LIB_PORT=	multimedia/libde265
AZBSD_LIB_CONF=	lib libde265 multimedia/libde265 static,shared; take libde265 1.1.3 https://github.com/strukturag/libde265/releases/download/v1.1.3/libde265-1.1.3.tar.gz 554228bd17788c99a7e63b37ab5634722190e6e2bf60c1dcb01cef328e133905 libde265-1.1.3
AZBSD_LIB_FILES=	deps/libde265-1.1.3.patch
AZBSD_HASH_OFFICIAL=	multimedia/libde265

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
