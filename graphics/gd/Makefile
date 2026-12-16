# graphics/gd of azsupport/ports: the shared library gd of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libgd
PORTVERSION=	2.4.0pre20261007
PORTEPOCH=	1
CATEGORIES=	graphics
MASTER_SITES=	https://codeload.github.com/libgd/libgd/tar.gz/3e04b12b67e91bd60528421bbff490eb4b181247?dummy=/:take
DISTFILES=	libgd-2.4.0pre20261007.tar.gz:take

COMMENT=	Graphics library for fast creation of images (of azsupport/ports)
WWW=		https://libgd.github.io/ \
		https://github.com/azsupport/ports

LICENSE=	MIT

LIB_DEPENDS=	libfreetype.so:print/freetype2 \
		libiconv.so:converters/libiconv \
		libimagequant.so:graphics/libimagequant \
		libjpeg.so:graphics/mozjpeg \
		libpng16.so:graphics/png \
		libwebp.so:graphics/webp

CONFLICTS_INSTALL=	??-libgd mummer

AZBSD_LIB=		gd
AZBSD_LIB_PORT=	graphics/gd
AZBSD_LIB_CONF=	lib gd graphics/gd static,shared; take gd 2.4.0pre20261007 https://codeload.github.com/libgd/libgd/tar.gz/3e04b12b67e91bd60528421bbff490eb4b181247?dummy=/libgd-2.4.0pre20261007.tar.gz bb3de719120df8661f822171adb337d20158d5f5ae51398d8964b9db90a74d08 libgd-3e04b12b67e91bd60528421bbff490eb4b181247; needs gd freetype2 libiconv mozjpeg png webp
AZBSD_LIB_FILES=	deps/gd-2.4.0pre20261007 deps/gd-2.4.0pre20261007.patch
AZBSD_HASH_OFFICIAL=	graphics/gd

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
