# net/libmaxminddb of azsupport/ports: the shared library libmaxminddb of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libmaxminddb
PORTVERSION=	1.14.1
CATEGORIES=	net

COMMENT=	Library for the MaxMind DB file format used for GeoIP2 (of azsupport/ports)
WWW=		https://github.com/maxmind/libmaxminddb \
		https://github.com/azsupport/ports

LICENSE=	APACHE20

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		libmaxminddb
AZBSD_LIB_PORT=	net/libmaxminddb
AZBSD_LIB_CONF=	lib libmaxminddb net/libmaxminddb shared
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	net/libmaxminddb

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
