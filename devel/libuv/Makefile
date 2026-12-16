# devel/libuv of azsupport/ports: the shared library libuv of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libuv
PORTVERSION=	1.53.0
CATEGORIES=	devel
MASTER_SITES=	https://dist.libuv.org/dist/v1.53.0/:take
DISTFILES=	libuv-v1.53.0-dist.tar.gz:take

COMMENT=	Multi-platform support library with a focus on asynchronous I/O (of azsupport/ports)
WWW=		https://github.com/libuv/libuv \
		https://github.com/azsupport/ports

LICENSE=	MIT

AZBSD_LIB=		libuv
AZBSD_LIB_PORT=	devel/libuv
AZBSD_LIB_CONF=	lib libuv devel/libuv shared; take libuv 1.53.0 https://dist.libuv.org/dist/v1.53.0/libuv-v1.53.0-dist.tar.gz 21425fa398be98b51181a1885df31428092d5435c4373a396351e427322e5f1b libuv-1.53.0
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	devel/libuv

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
