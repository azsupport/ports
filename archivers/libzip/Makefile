# archivers/libzip of azsupport/ports: the shared library libzip of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libzip
PORTVERSION=	1.12.1
CATEGORIES=	archivers devel

COMMENT=	C library for reading, creating, and modifying ZIP archives (of azsupport/ports)
WWW=		https://libzip.org/ \
		https://github.com/azsupport/ports

LICENSE=	BSD3CLAUSE

LIB_DEPENDS=	libzstd.so:archivers/zstd

USES=		ssl

AZBSD_LIB=		libzip
AZBSD_LIB_PORT=	archivers/libzip
AZBSD_LIB_CONF=	lib libzip archivers/libzip static,shared
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	archivers/libzip

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
