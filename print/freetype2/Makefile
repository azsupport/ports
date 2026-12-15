# print/freetype2 of azsupport/ports: the shared library freetype2 of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	freetype2
PORTVERSION=	2.15.0
CATEGORIES=	print
MASTER_SITES=	https://download.savannah.gnu.org/releases/freetype/:take \
		https://downloads.sourceforge.net/project/freetype/freetype2/2.15.0/:take
DISTFILES=	freetype-2.15.0.tar.xz:take

COMMENT=	Free and portable TrueType font rendering engine (of azsupport/ports)
WWW=		https://freetype.org/ \
		https://github.com/azsupport/ports

LICENSE=	FTL GPLv2+
LICENSE_COMB=	dual
LICENSE_NAME_FTL=	The FreeType Project license
LICENSE_PERMS_FTL=	dist-mirror dist-sell pkg-mirror pkg-sell auto-accept
LICENSE_TEXT_FTL=	the licence files of freetype2 are those of this directory named freetype2-*

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		freetype2
AZBSD_LIB_PORT=	print/freetype2
AZBSD_LIB_CONF=	lib freetype2 print/freetype2 static,shared; take freetype2 2.15.0 https://download.savannah.gnu.org/releases/freetype/freetype-2.15.0.tar.xz,https://downloads.sourceforge.net/project/freetype/freetype2/2.15.0/freetype-2.15.0.tar.xz 93cd47eb719c325107f2d3cf087d06299e944c3b48a40b55537302304dea1dd5 freetype-2.15.0
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	print/freetype2

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
