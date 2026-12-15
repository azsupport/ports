# devel/libffi of azsupport/ports: the shared library libffi of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libffi
PORTVERSION=	3.8.3
CATEGORIES=	devel
MASTER_SITES=	https://github.com/libffi/libffi/releases/download/v3.8.3/:take
DISTFILES=	libffi-3.8.3.tar.gz:take

COMMENT=	Foreign Function Interface (of azsupport/ports)
WWW=		https://sourceware.org/libffi/ \
		https://github.com/azsupport/ports

LICENSE=	MIT

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		libffi
AZBSD_LIB_PORT=	devel/libffi
AZBSD_LIB_CONF=	lib libffi devel/libffi shared; take libffi 3.8.3 https://github.com/libffi/libffi/releases/download/v3.8.3/libffi-3.8.3.tar.gz ec4eced49619165c5a18a66b00a0a501250e74eb1b0e7b6547c8beabf95a98e2 libffi-3.8.3
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	devel/libffi

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
