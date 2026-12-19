# devel/gettext-runtime of azsupport/ports: the shared library gettext of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	gettext-runtime
PORTVERSION=	1.0
CATEGORIES=	devel

COMMENT=	GNU gettext runtime libraries and programs (of azsupport/ports)
WWW=		https://www.gnu.org/software/gettext/ \
		https://github.com/azsupport/ports

# the licence of what this package has: libintl alone: the GPLv3+ of its port is that of the programs of gettext-runtime (LICENSE of devel/gettext-runtime: LGPL21+ GPLv3+, multi)
LICENSE=	LGPL21+

LIB_DEPENDS=	libiconv.so:converters/libiconv

AZBSD_LIB=		gettext
AZBSD_LIB_PORT=	devel/gettext-runtime
AZBSD_LIB_CONF=	lib gettext devel/gettext-runtime static,shared; needs gettext libiconv
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	devel/gettext-runtime devel/gettext

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
