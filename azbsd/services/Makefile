# azbsd/services: the package azbsd-services (aZ, 26.11.2026 15:48: «везде делаем
# azbsd-services»), the trigger of pkg that names, at the end of a transaction, the
# commands that restart the services of the packages of azbsd it touched and that
# rc.conf enables:
# share/pkg/triggers/azbsd-services.ucl (files/; Mk/bsd.overlay.mk gives the packages
# their directories share/azbsd/services/<service>), before in the package azbsd.
# Every port of a library of the shared tree needs it to run
# (azbsd/azbsd/Makefile.lib); a file of run time only, not in the hash of a port
# that would need it to build (AZBSD_HASH_NOT_FOR_DEPENDENTS).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	services
PORTVERSION=	261213
CATEGORIES=	azbsd sysutils
PKGNAMEPREFIX=	azbsd-
DISTFILES=

COMMENT=	Trigger of pkg naming the services of our packages to restart
WWW=		https://github.com/azsupport/ports

LICENSE=	BSD2CLAUSE

NO_BUILD=	yes
NO_ARCH=	yes
NO_WRKSUBDIR=	yes

AZBSD_HASH_NOT_FOR_DEPENDENTS=	${FILESDIR}/azbsd-services.ucl
PLIST_FILES=	share/pkg/triggers/azbsd-services.ucl

.include "${.CURDIR:H}/azbsd/Makefile.common"

do-install:
	@${MKDIR} ${STAGEDIR}${PREFIX}/share/pkg/triggers
	${INSTALL_DATA} ${FILESDIR}/azbsd-services.ucl ${STAGEDIR}${PREFIX}/share/pkg/triggers

.include <bsd.port.mk>
