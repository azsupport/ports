# azbsd/c-ares: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf and curl-deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	c-ares
PORTVERSION=	1.34.9
CATEGORIES=	azbsd dns
MASTER_SITES=	https://github.com/c-ares/c-ares/releases/download/v1.34.9/:bundle
PKGNAMEPREFIX=	azbsd-
DISTFILES=	c-ares-1.34.9.tar.gz:bundle

COMMENT=	c-ares of /usr/local/azbsd (shared; bundle, dns/c-ares)
WWW=		https://github.com/azsupport/ports

LICENSE=	MIT

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		c-ares
AZBSD_LIB_PORT=	bundle
AZBSD_LIB_CONF=	lib c-ares bundle static,shared; c-ares 1.34.9 dns/c-ares https://github.com/c-ares/c-ares c-ares-1.34.9.tar.gz 9364b70a12eb59a06830fb488d9357f90100dff0d98b23ea3593a183d43e6f2f https://github.com/c-ares/c-ares/releases/download/v1.34.9/c-ares-1.34.9.tar.gz
AZBSD_LIB_NEEDS=
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
