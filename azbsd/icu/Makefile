# azbsd/icu: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	icu
PORTVERSION=	76.1
CATEGORIES=	azbsd devel
PKGNAMEPREFIX=	azbsd-

COMMENT=	icu of /usr/local/azbsd (shared; devel/icu)
WWW=		https://github.com/azsupport/ports

LICENSE=	BSD-3-Clause Unicode-3.0
LICENSE_COMB=	multi

AZBSD_LIB=		icu
AZBSD_LIB_PORT=	devel/icu
AZBSD_LIB_CONF=	lib icu devel/icu static,shared
AZBSD_LIB_NEEDS=
AZBSD_LIB_FILES=	deps/icu-76_1.patch
AZBSD_HASH_OFFICIAL=	devel/icu

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
