# devel/icu of azsupport/ports: the shared library icu of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	icu
PORTVERSION=	79.1
PORTEPOCH=	1
CATEGORIES=	devel
MASTER_SITES=	https://github.com/unicode-org/icu/releases/download/release-79.1/:take
DISTFILES=	icu4c-79.1-sources.tgz:take

COMMENT=	International Components for Unicode (from IBM) (of azsupport/ports)
WWW=		https://icu.unicode.org/ \
		https://github.com/unicode-org/icu \
		https://github.com/azsupport/ports

LICENSE=	BSD-3-Clause Unicode-3.0
LICENSE_COMB=	multi

AZBSD_LIB=		icu
AZBSD_LIB_PORT=	devel/icu
AZBSD_LIB_CONF=	lib icu devel/icu static,shared; take icu 79.1 https://github.com/unicode-org/icu/releases/download/release-79.1/icu4c-79.1-sources.tgz 06fa63ecb521048f8082f12ad988f6b678d90cbd88aafce24cbc94902b191d99 icu/source
AZBSD_LIB_FILES=	deps/icu-79.1.patch
AZBSD_HASH_OFFICIAL=	devel/icu

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
