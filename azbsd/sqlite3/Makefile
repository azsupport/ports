# azbsd/sqlite3: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	sqlite3
PORTVERSION=	3.55.0
CATEGORIES=	azbsd databases
MASTER_SITES=	https://sqlite.org/2026/:take \
		https://www.sqlite.org/2026/:take
PKGNAMEPREFIX=	azbsd-
DISTFILES=	sqlite-src-3550000.zip:take

COMMENT=	sqlite3 of /usr/local/azbsd (shared; databases/sqlite3)
WWW=		https://github.com/azsupport/ports

LICENSE=	PD

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		sqlite3
AZBSD_LIB_PORT=	databases/sqlite3
AZBSD_LIB_CONF=	lib sqlite3 databases/sqlite3 shared; take sqlite3 3.55.0 https://sqlite.org/2026/sqlite-src-3550000.zip,https://www.sqlite.org/2026/sqlite-src-3550000.zip 253298b330bb5c78035db3334610b7aad3f03f92f6079a667ab22d58e3c91a8f sqlite-src-3550000
AZBSD_LIB_NEEDS=
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	databases/sqlite3

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
