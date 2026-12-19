# www/libnghttp2 of azsupport/ports: the shared library nghttp2 of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf and curl-deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	nghttp2
PORTVERSION=	1.71.0
CATEGORIES=	www net
MASTER_SITES=	https://github.com/nghttp2/nghttp2/releases/download/v1.71.0/:bundle
PKGNAMEPREFIX=	lib
DISTFILES=	nghttp2-1.71.0.tar.xz:bundle

COMMENT=	HTTP/2 C Library (of azsupport/ports)
WWW=		https://nghttp2.org/ \
		https://github.com/nghttp2/nghttp2 \
		https://github.com/azsupport/ports

LICENSE=	MIT

AZBSD_LIB=		nghttp2
AZBSD_LIB_PORT=	bundle
AZBSD_LIB_CONF=	lib nghttp2 bundle static,shared; nghttp2 1.71.0 www/libnghttp2 https://github.com/nghttp2/nghttp2 nghttp2-1.71.0.tar.xz c0f55121d88650e4b9227aec28cebaf664d2417ca60fe70be0f8d38829f52116 https://github.com/nghttp2/nghttp2/releases/download/v1.71.0/nghttp2-1.71.0.tar.xz
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
