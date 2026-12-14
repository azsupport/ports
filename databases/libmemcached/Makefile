# databases/libmemcached of azsupport/ports: the shared library libmemcached of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libmemcached
PORTVERSION=	1.2.0
CATEGORIES=	databases

COMMENT=	C/C++ client library and tools for the memcached server (of azsupport/ports)
WWW=		https://awesomized.github.io/libmemcached/ \
		https://github.com/awesomized/libmemcached \
		https://github.com/azsupport/ports

LICENSE=	BSD3CLAUSE

AZBSD_LIB=		libmemcached
AZBSD_LIB_PORT=	databases/libmemcached
AZBSD_LIB_CONF=	lib libmemcached databases/libmemcached static,shared
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	databases/libmemcached

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
