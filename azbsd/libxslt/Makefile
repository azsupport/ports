# azbsd/libxslt: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libxslt
PORTVERSION=	1.1.45
CATEGORIES=	azbsd textproc
PKGNAMEPREFIX=	azbsd-

COMMENT=	libxslt of /usr/local/azbsd (shared; textproc/libxslt)
WWW=		https://github.com/azsupport/ports

LICENSE=	MIT

AZBSD_LIB=		libxslt
AZBSD_LIB_PORT=	textproc/libxslt
AZBSD_LIB_CONF=	lib libxslt textproc/libxslt shared; needs libxslt libxml2
AZBSD_LIB_NEEDS=	libxml2
AZBSD_LIB_FILES=	deps/libxslt-1.1.45.patch
AZBSD_HASH_OFFICIAL=	textproc/libxslt

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
