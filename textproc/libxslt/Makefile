# textproc/libxslt of azsupport/ports: the shared library libxslt of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libxslt
PORTVERSION=	1.1.45
CATEGORIES=	textproc gnome

COMMENT=	XML stylesheet transformation library (of azsupport/ports)
WWW=		https://gitlab.gnome.org/GNOME/libxslt/ \
		https://github.com/azsupport/ports

LICENSE=	MIT

LIB_DEPENDS=	libxml2.so:textproc/libxml2

AZBSD_LIB=		libxslt
AZBSD_LIB_PORT=	textproc/libxslt
AZBSD_LIB_CONF=	lib libxslt textproc/libxslt shared; needs libxslt libxml2
AZBSD_LIB_FILES=	deps/libxslt-1.1.45.patch
AZBSD_HASH_OFFICIAL=	textproc/libxslt

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
