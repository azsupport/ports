# security/libssh2 of azsupport/ports: the shared library libssh2 of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf and curl-deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libssh2
PORTVERSION=	1.11.1
PORTEPOCH=	3
CATEGORIES=	security devel
MASTER_SITES=	https://github.com/libssh2/libssh2/releases/download/libssh2-1.11.1/:bundle
DISTFILES=	libssh2-1.11.1.tar.xz:bundle

COMMENT=	Library implementing the SSH2 protocol (of azsupport/ports)
WWW=		https://www.libssh2.org/ \
		https://github.com/azsupport/ports

LICENSE=	BSD3CLAUSE

USES=		ssl

AZBSD_LIB=		libssh2
AZBSD_LIB_PORT=	bundle
AZBSD_LIB_CONF=	lib libssh2 bundle static,shared; libssh2 1.11.1 security/libssh2 https://github.com/libssh2/libssh2 libssh2-1.11.1.tar.xz 9954cb54c4f548198a7cbebad248bdc87dd64bd26185708a294b2b50771e3769 https://github.com/libssh2/libssh2/releases/download/libssh2-1.11.1/libssh2-1.11.1.tar.xz
AZBSD_LIB_FILES=	curl/build-libcurl.sh curl/libssh2-1.11.1.patch
AZBSD_HASH_OFFICIAL=

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
