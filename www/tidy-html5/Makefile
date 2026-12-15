# www/tidy-html5 of azsupport/ports: the shared library tidy of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	tidy-html5
PORTVERSION=	5.8.0
CATEGORIES=	www

COMMENT=	Tidy tidies HTML and XML documents (of azsupport/ports)
WWW=		https://www.html-tidy.org/ \
		https://github.com/azsupport/ports

LICENSE=	MIT

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		tidy
AZBSD_LIB_PORT=	www/tidy-html5
AZBSD_LIB_CONF=	lib tidy www/tidy-html5 shared
AZBSD_LIB_FILES=	deps/tidy-5.8.0.patch
AZBSD_HASH_OFFICIAL=	www/tidy-html5

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
