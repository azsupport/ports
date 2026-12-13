# azbsd/gd: made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	gd
PORTVERSION=	2.4.0pre20261007
CATEGORIES=	azbsd graphics
MASTER_SITES=	https://codeload.github.com/libgd/libgd/tar.gz/3e04b12b67e91bd60528421bbff490eb4b181247?dummy=/:take
PKGNAMEPREFIX=	azbsd-
DISTFILES=	libgd-2.4.0pre20261007.tar.gz:take

COMMENT=	gd of /usr/local/azbsd (shared; graphics/gd)
WWW=		https://github.com/azsupport/ports

LICENSE=	MIT

LIB_DEPENDS=	libimagequant.so:graphics/libimagequant

AZBSD_LIB=		gd
AZBSD_LIB_PORT=	graphics/gd
AZBSD_LIB_CONF=	lib gd graphics/gd static,shared; take gd 2.4.0pre20261007 https://codeload.github.com/libgd/libgd/tar.gz/3e04b12b67e91bd60528421bbff490eb4b181247?dummy=/libgd-2.4.0pre20261007.tar.gz bb3de719120df8661f822171adb337d20158d5f5ae51398d8964b9db90a74d08 libgd-3e04b12b67e91bd60528421bbff490eb4b181247; needs gd freetype2 libiconv mozjpeg png webp
AZBSD_LIB_NEEDS=	freetype2 libiconv mozjpeg png webp
AZBSD_LIB_FILES=	deps/gd-2.4.0pre20261007 deps/gd-2.4.0pre20261007.patch
AZBSD_HASH_OFFICIAL=	graphics/gd

.include "${.CURDIR:H}/azbsd/Makefile.lib"
.include <bsd.port.mk>
