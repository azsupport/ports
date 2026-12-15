# devel/readline of azsupport/ports: the shared library readline of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	readline
PORTVERSION=	8.3.6
CATEGORIES=	devel

COMMENT=	Library for editing command lines as they are typed (of azsupport/ports)
WWW=		https://tiswww.case.edu/php/chet/readline/rltop.html \
		https://github.com/azsupport/ports

LICENSE=	GPLv3

AZBSD_LIB=		readline
AZBSD_LIB_PORT=	devel/readline
AZBSD_LIB_CONF=	lib readline devel/readline static,shared
AZBSD_LIB_FILES=	deps/readline-8.3.6.patch
AZBSD_HASH_OFFICIAL=	devel/readline

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
