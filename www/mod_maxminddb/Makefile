# www/mod_maxminddb: the mod_maxminddb of azsupport/ports in the place of the
# official www/mod_maxminddb (aZ, 10.11.2026): the official port with
# libmaxminddb the shared library of azbsd (net/libmaxminddb, the library port of this
# tree, as the official one takes it: our ports link each other's shared libraries, aZ
# 10.11.2026, nginx takes the same one; until 14.12.2026 the package azbsd-libmaxminddb
# with the run path /usr/local/azbsd/lib); for the Apache of this tree (www/apache24).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	mod_maxminddb
PORTVERSION=	1.3.0
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	www
# the package apache24-mod_maxminddb (aZ, 21.11.2026: the name with the version first,
# as php84, as apache24-suexec), in the place of the official ap24-mod_maxminddb
PKGNAMEPREFIX=	apache24-
CONFLICTS_INSTALL=	ap24-mod_maxminddb

MAINTAINER=	github@azsupport.com
COMMENT=	MaxMind DB Apache Module (of azsupport/ports)
WWW=		https://github.com/maxmind/mod_maxminddb \
		https://github.com/azsupport/ports

LICENSE=	APACHE20
LICENSE_FILE=	${WRKSRC}/LICENSE

LIB_DEPENDS=	libmaxminddb.so:net/libmaxminddb

USES=		apache autoreconf compiler:c11 gmake
GNU_CONFIGURE=	yes
USE_GITHUB=	yes
GH_ACCOUNT=	maxmind

# maxminddb.h and maxminddb_config.h alone in a directory of the work (the
# include directory of /usr/local has others, GNU iconv.h among them); in CFLAGS too,
# which src/Makefile.am gives apxs (not CPPFLAGS); -lmaxminddb of azbsd through apxs, by
# the hints of ldconfig
CPPFLAGS+=	-I${WRKDIR}/azbsd
CFLAGS+=	-I${WRKDIR}/azbsd
LDFLAGS+=	-L${LOCALBASE}/lib

post-patch:
	@${REINPLACE_CMD} -e 's|%%LIBEXECDEST%%|${STAGEDIR}${PREFIX}/${APACHEMODDIR}|g' ${WRKSRC}/src/Makefile.am

pre-configure:
	@${MKDIR} ${WRKDIR}/azbsd
	@${LN} -sf ${LOCALBASE}/include/maxminddb.h ${LOCALBASE}/include/maxminddb_config.h ${WRKDIR}/azbsd/

pre-install:
	@${MKDIR} ${STAGEDIR}${PREFIX}/${APACHEMODDIR}

# the module stripped: apxs installs it as it was linked (no debug in our packages,
# aZ 17.11.2026)
post-install:
	@${SETENV} STRIP_CMD="${STRIP_CMD}" ${SH} ${.CURDIR:H:H}/tools/strip-elf.sh ${STAGEDIR}${PREFIX}/${APACHEMODDIR}

.include <bsd.port.mk>
