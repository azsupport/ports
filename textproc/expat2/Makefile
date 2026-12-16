# textproc/expat2 of azsupport/ports: the shared library expat of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	expat
PORTVERSION=	2.11.0
CATEGORIES=	textproc

COMMENT=	XML 1.0 parser written in C (of azsupport/ports)
WWW=		https://github.com/libexpat/libexpat \
		https://github.com/azsupport/ports

LICENSE=	MIT

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		expat
AZBSD_LIB_PORT=	textproc/expat2
AZBSD_LIB_CONF=	lib expat textproc/expat2 static,shared
AZBSD_LIB_FILES=	deps/expat-2.11.0.patch
AZBSD_HASH_OFFICIAL=	textproc/expat2

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
