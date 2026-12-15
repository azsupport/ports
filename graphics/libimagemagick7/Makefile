# graphics/libimagemagick7: the libraries of the ImageMagick 7 of azsupport/ports in
# a package of their own (aZ, 14.11.2026), which the programs (ImageMagick7,
# ImageMagick67) and imagick7 of PHP depend on, so that PHP needs no programs: its
# shared libMagickCore-7.so and libMagickWand-7.so with lib/ImageMagick-7.*, its headers
# (include/ImageMagick-7), .pc files (libdata/pkgconfig) and bin/MagickWand-config,
# bin/MagickCore-config (the link line), which imagick7 runs; etc/ImageMagick-7 (its
# configuration, with the policy graphics/ImageMagick7/files/policy.xml, which the
# libraries read) and share/ImageMagick-7, the licences and
# share/doc/ImageMagick7/VERSIONS, all in /usr/local, where the official port has them.
# tools/imagemagick-build.sh makes the official port of the pinned commit with the
# release of the take line of imagemagick.conf (a distfile of this port), builds it
# shared against the shared libraries of azbsd in /usr/local/lib (their library ports,
# by the hints of ldconfig), and keeps all but the programs (AZBSD_IM_PART=lib). Until
# 14.12.2026 the libraries, headers, .pc files and config scripts were in /usr/local/azbsd
# (with its run path), and it built a static ImageMagick 7 too, against the static tree of
# azbsd/azbsd (frozen: aZ, 14.12.2026 12:42), for the static imagick of PHP built on a server.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libimagemagick
DISTVERSION=	7.1.2-37
CATEGORIES=	graphics
# the take line of graphics/ImageMagick7/files/imagemagick.conf
MASTER_SITES=	https://download.imagemagick.org/archive/releases/ \
		https://ftp.acc.umu.se/mirror/imagemagick.org/ftp/releases/ \
		https://mirror.dogado.de/imagemagick/releases/
PKGNAMESUFFIX=	7
DISTNAME=	ImageMagick-${DISTVERSION}
DISTFILES=	${DISTNAME}.tar.xz

COMMENT=	Libraries, headers and policy of ImageMagick 7 (for magick and imagick7)
WWW=		https://imagemagick.org/ \
		https://github.com/azsupport/ports

# the licence name of build-az.sh, a licence the framework knows (Mk/bsd.licenses.db.mk):
# no LICENSE_NAME, LICENSE_PERMS or LICENSE_TEXT (an error of check-license for a known
# licence); its file, beside its LICENSE and catalog.mk, says it is standard, and the
# LICENSE and NOTICE of ImageMagick are next to it, ImageMagick<6|7>-LICENSE and -NOTICE
# (tools/imagemagick-build.sh)
LICENSE=	ImageMagick

# the libraries of azbsd libMagickWand-7.so and the other shared libraries link (their
# NEEDED), those of the library ports (their interfaces in its hash, tools/build.sh),
# fontconfig among them
LIB_DEPENDS=	libfontconfig.so:x11-fonts/fontconfig \
		libfreetype.so:print/freetype2 \
		libheif.so:graphics/libheif \
		libjpeg.so:graphics/mozjpeg \
		liblcms2.so:graphics/lcms2 \
		libpng16.so:graphics/png \
		libwebp.so:graphics/webp

USES=		gmake perl5 pkgconfig
USE_PERL5=	build

# the official package (both flavors) has its configuration in etc/ImageMagick-7
CONFLICTS_INSTALL=	ImageMagick7-nox11

NO_WRKSUBDIR=	yes
EXTRACT_ONLY=

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.common"

AZBSD_IM_ENV=	AZBSD_IM_CONF=${.CURDIR:H}/ImageMagick7/files/imagemagick.conf AZBSD_IM_PART=lib
# the conf and the policy of graphics/ImageMagick7, which tools/imagemagick-build.sh
# reads: in its azbsd_hash (tools/build.sh)
AZBSD_HASH_FILES=	${.CURDIR:H}/ImageMagick7/files

post-fetch:
	@${SETENV} ${AZBSD_ENV} ${AZBSD_IM_ENV} ${SH} ${AZBSD_TOOLS}/imagemagick-build.sh --fetch imagemagick7

do-build:
	@cd ${WRKDIR} && ${SETENV} ${AZBSD_ENV} ${AZBSD_IM_ENV} ${SH} ${AZBSD_TOOLS}/imagemagick-build.sh imagemagick7

do-install:
	@${AZBSD_COPY_STAGE}

post-install:
	@${AZBSD_PLIST}

.include <bsd.port.mk>
