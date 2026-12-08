# graphics/libimagemagick7: the libraries of the ImageMagick 7 of azsupport/ports in
# a package of their own (aZ, 14.11.2026), which the programs (imagemagick7,
# imagemagick67) and imagick7 of PHP depend on, so that PHP needs no programs: its
# shared libMagickCore-7.so and libMagickWand-7.so with lib/ImageMagick-7.* in
# /usr/local/azsupport/lib, its headers (include/ImageMagick-7), .pc files and
# bin/MagickWand-config, bin/MagickCore-config there (the link line with the run
# path), which imagick7 runs; its static libraries, headers and config scripts in
# /usr/local/azsupport/static, for the static imagick of PHP built on a server
# (azsupport-menu.sh); etc/ImageMagick-7 (its configuration, with the policy
# graphics/imagemagick7/files/policy.xml, which the libraries read) and
# share/ImageMagick-7 in /usr/local, the licences and share/doc/ImageMagick7/VERSIONS.
# tools/imagemagick-build.sh makes the official port of the pinned commit with the
# release of the take line of imagemagick.conf (a distfile of this port), builds it
# twice, static against the static tree of azsupport, shared against its shared tree (run
# path /usr/local/azsupport/lib), and keeps all but the programs (AZSUPPORT_IM_PART=lib).
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libimagemagick
DISTVERSION=	7.1.2-37
CATEGORIES=	graphics
# the take line of graphics/imagemagick7/files/imagemagick.conf
MASTER_SITES=	https://download.imagemagick.org/archive/releases/ \
		https://ftp.acc.umu.se/mirror/imagemagick.org/ftp/releases/ \
		https://mirror.dogado.de/imagemagick/releases/
PKGNAMESUFFIX=	7
DISTNAME=	ImageMagick-${DISTVERSION}
DISTFILES=	${DISTNAME}.tar.xz

COMMENT=	Libraries, headers and policy of ImageMagick 7 (for magick and imagick7)
WWW=		https://imagemagick.org/ \
		https://github.com/azsupport/ports

# the licence name of build-az.sh
LICENSE=	ImageMagick
LICENSE_NAME=	ImageMagick License
LICENSE_TEXT=	The licence is in share/licenses/ImageMagick7/LICENSE
LICENSE_PERMS=	dist-mirror dist-sell pkg-mirror pkg-sell auto-accept

# the static tree for the static libraries, the shared tree for libMagickWand-7.so,
# which links it
BUILD_DEPENDS=	${AZSUPPORT_STATIC}/lib/libheif.a:azsupport/azsupport \
		${AZSUPPORT_PREFIX}/lib/libheif.so:azsupport/azsupport
RUN_DEPENDS=	${AZSUPPORT_PREFIX}/lib/libheif.so:azsupport/azsupport
# the libraries of azsupport in its hash (tools/build.sh) besides libheif: those its shared
# libraries link (their NEEDED), and their headers in the static tree
AZSUPPORT_HASH_LIBS=	fontconfig freetype2 lcms2 mozjpeg png webp
# its static libraries are its own objects (PHP built on a server links them with the
# archives of azsupport): no code of azsupport in its package
AZSUPPORT_STATIC_LIBS=	none

USES=		gmake perl5 pkgconfig
USE_PERL5=	build

# the official package (both flavors) has its configuration in etc/ImageMagick-7
# (ImageMagick7 listed since 08.12.2026: until then the name of our programs too)
CONFLICTS_INSTALL=	ImageMagick7 ImageMagick7-nox11

NO_WRKSUBDIR=	yes
EXTRACT_ONLY=

.include "${.CURDIR:H:H}/azsupport/azsupport/Makefile.common"

AZSUPPORT_IM_ENV=	AZSUPPORT_IM_CONF=${.CURDIR:H}/imagemagick7/files/imagemagick.conf AZSUPPORT_IM_PART=lib
# the conf and the policy of graphics/imagemagick7, which tools/imagemagick-build.sh
# reads: in its azsupport_hash (tools/build.sh)
AZSUPPORT_HASH_FILES=	${.CURDIR:H}/imagemagick7/files

post-fetch:
	@${SETENV} ${AZSUPPORT_ENV} ${AZSUPPORT_IM_ENV} ${SH} ${AZSUPPORT_TOOLS}/imagemagick-build.sh --fetch imagemagick7

do-build:
	@cd ${WRKDIR} && ${SETENV} ${AZSUPPORT_ENV} ${AZSUPPORT_IM_ENV} ${SH} ${AZSUPPORT_TOOLS}/imagemagick-build.sh imagemagick7

do-install:
	@${AZSUPPORT_COPY_STAGE}

post-install:
	@${AZSUPPORT_PLIST}

.include <bsd.port.mk>
