# devel/libevent of azsupport/ports: the shared library libevent of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libevent
PORTVERSION=	2.1.13
CATEGORIES=	devel

COMMENT=	API for executing callback functions on events or timeouts (of azsupport/ports)
WWW=		https://libevent.org/ \
		https://github.com/azsupport/ports

LICENSE=	BSD3CLAUSE

USES=		ssl

CONFLICTS_INSTALL=	libevent-devel

AZBSD_LIB=		libevent
AZBSD_LIB_PORT=	devel/libevent
AZBSD_LIB_CONF=	lib libevent devel/libevent static,shared
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	devel/libevent

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
