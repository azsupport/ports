# azbsd/readline: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	readline
PORTVERSION=	8.3.6
CATEGORIES=	azbsd devel
PKGNAMEPREFIX=	azbsd-

COMMENT=	readline of /usr/local/azbsd (shared; devel/readline)
WWW=		https://github.com/azsupport/ports

LICENSE=	GPLv3

AZBSD_LIB=		readline
AZBSD_LIB_PORT=	devel/readline
AZBSD_LIB_CONF=	lib readline devel/readline static,shared
AZBSD_LIB_NEEDS=
AZBSD_LIB_FILES=	deps/readline-8.3.6.patch
AZBSD_HASH_OFFICIAL=	devel/readline

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
