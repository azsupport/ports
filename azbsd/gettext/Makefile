# azbsd/gettext: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	gettext
PORTVERSION=	1.0
CATEGORIES=	azbsd devel
PKGNAMEPREFIX=	azbsd-

COMMENT=	gettext of /usr/local/azbsd (shared; devel/gettext-runtime)
WWW=		https://github.com/azsupport/ports

# the licence of what this package has: libintl alone: the GPLv3+ of its port is that of the programs of gettext-runtime (LICENSE of devel/gettext-runtime: LGPL21+ GPLv3+, multi)
LICENSE=	LGPL21+

AZBSD_LIB=		gettext
AZBSD_LIB_PORT=	devel/gettext-runtime
AZBSD_LIB_CONF=	lib gettext devel/gettext-runtime static,shared; needs gettext libiconv
AZBSD_LIB_NEEDS=	libiconv
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	devel/gettext-runtime devel/gettext

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
