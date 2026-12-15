# devel/oniguruma of azsupport/ports: the shared library oniguruma of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	oniguruma
PORTVERSION=	6.9.10
CATEGORIES=	devel textproc

COMMENT=	Regular expressions library compatible with POSIX/GNU/Perl (of azsupport/ports)
WWW=		https://github.com/kkos/oniguruma \
		https://github.com/azsupport/ports

LICENSE=	BSD2CLAUSE

AZBSD_LIB_CC=	base

AZBSD_LIB=		oniguruma
AZBSD_LIB_PORT=	devel/oniguruma
AZBSD_LIB_CONF=	lib oniguruma devel/oniguruma static,shared
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	devel/oniguruma

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
