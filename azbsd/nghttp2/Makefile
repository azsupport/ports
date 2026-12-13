# azbsd/nghttp2: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf and curl-deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	nghttp2
PORTVERSION=	1.71.0
CATEGORIES=	azbsd www
MASTER_SITES=	https://github.com/nghttp2/nghttp2/releases/download/v1.71.0/:bundle
PKGNAMEPREFIX=	azbsd-
DISTFILES=	nghttp2-1.71.0.tar.xz:bundle

COMMENT=	nghttp2 of /usr/local/azbsd (shared; bundle, www/libnghttp2)
WWW=		https://github.com/azsupport/ports

LICENSE=	MIT

AZBSD_LIB=		nghttp2
AZBSD_LIB_PORT=	bundle
AZBSD_LIB_CONF=	lib nghttp2 bundle static,shared; nghttp2 1.71.0 www/libnghttp2 https://github.com/nghttp2/nghttp2 nghttp2-1.71.0.tar.xz c0f55121d88650e4b9227aec28cebaf664d2417ca60fe70be0f8d38829f52116 https://github.com/nghttp2/nghttp2/releases/download/v1.71.0/nghttp2-1.71.0.tar.xz
AZBSD_LIB_NEEDS=
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
