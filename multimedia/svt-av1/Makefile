# multimedia/svt-av1 of azsupport/ports: the shared library svtav1 of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	svt-av1
PORTVERSION=	4.3.1
CATEGORIES=	multimedia

COMMENT=	Scalable AV1 encoder (of azsupport/ports)
WWW=		https://01.org/svt \
		https://github.com/azsupport/ports

LICENSE=	BSD2CLAUSE BSD3CLAUSE MIT
LICENSE_COMB=	multi

CONFLICTS_INSTALL=	svt-av1-hdr

AZBSD_LIB=		svtav1
AZBSD_LIB_PORT=	multimedia/svt-av1
AZBSD_LIB_CONF=	lib svtav1 multimedia/svt-av1 static,shared
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	multimedia/svt-av1

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
