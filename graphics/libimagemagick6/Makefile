# graphics/libimagemagick6: the libraries of the ImageMagick 6 of azsupport/ports in
# a package of their own (aZ, 14.11.2026), which the programs (ImageMagick6,
# ImageMagick67) and imagick6 of PHP depend on, so that PHP needs no programs: its
# shared libMagickCore-6 and libMagickWand-6 with lib/ImageMagick-6.*, its headers
# (include/ImageMagick-6) and the .pc files with its version in the name
# (libdata/pkgconfig; those without it are of ImageMagick 7),
# libexec/ImageMagick-6/bin/MagickWand-config and MagickCore-config (the link line;
# imagick6 of PHP: --with-imagick=/usr/local/libexec/ImageMagick-6, as those of ImageMagick
# 7 in /usr/local/bin have the same names); etc/ImageMagick-6 (its configuration, with
# the policy graphics/ImageMagick7/files/policy.xml, which the libraries read) and
# share/ImageMagick-6, the licences and share/doc/ImageMagick6/VERSIONS, all in /usr/local.
# tools/imagemagick-build.sh makes the official port of the pinned commit with the
# release of the take line of imagemagick.conf (a distfile of this port), applies
# graphics/ImageMagick6/files/imagemagick6-*.patch, builds it against the shared
# libraries of azbsd in /usr/local/lib (their library ports, by the hints of ldconfig;
# until 14.12.2026 the libraries were in /usr/local/azbsd, with its run path) and keeps
# all but the programs (AZBSD_IM_PART=lib).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libimagemagick
DISTVERSION=	6.9.13-62
CATEGORIES=	graphics
# the take line of graphics/ImageMagick7/files/imagemagick.conf
MASTER_SITES=	https://download.imagemagick.org/archive/releases/ \
		https://ftp.acc.umu.se/mirror/imagemagick.org/ftp/releases/ \
		https://mirror.dogado.de/imagemagick/releases/
PKGNAMESUFFIX=	6
DISTNAME=	ImageMagick-${DISTVERSION}
DISTFILES=	${DISTNAME}.tar.xz

COMMENT=	Libraries, headers and policy of ImageMagick 6 (for convert and imagick6)
WWW=		https://legacy.imagemagick.org/ \
		https://github.com/azsupport/ports

# the licence name of build-az.sh, a licence the framework knows (Mk/bsd.licenses.db.mk):
# no LICENSE_NAME, LICENSE_PERMS or LICENSE_TEXT (an error of check-license for a known
# licence); its file, beside its LICENSE and catalog.mk, says it is standard, and the
# LICENSE and NOTICE of ImageMagick are next to it, ImageMagick<6|7>-LICENSE and -NOTICE
# (tools/imagemagick-build.sh)
LICENSE=	ImageMagick

# the libraries of azbsd its shared libraries link (their NEEDED), those of the library
# ports (their interfaces in its hash, tools/build.sh), fontconfig among them
LIB_DEPENDS=	libfontconfig.so:x11-fonts/fontconfig \
		libfreetype.so:print/freetype2 \
		libheif.so:graphics/libheif \
		libjpeg.so:graphics/mozjpeg \
		liblcms2.so:graphics/lcms2 \
		libpng16.so:graphics/png \
		libwebp.so:graphics/webp

USES=		gmake perl5 pkgconfig
USE_PERL5=	build

# the official package (both flavors) has its configuration in etc/ImageMagick-6
CONFLICTS_INSTALL=	ImageMagick6-nox11

NO_WRKSUBDIR=	yes
EXTRACT_ONLY=

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.common"

AZBSD_IM_ENV=	AZBSD_IM_CONF=${.CURDIR:H}/ImageMagick7/files/imagemagick.conf AZBSD_IM_PART=lib
# what tools/imagemagick-build.sh reads of the other ports: the conf and the policy
# of graphics/ImageMagick7, the patches of graphics/ImageMagick6 (in its azbsd_hash,
# tools/build.sh, so that a change of them builds it again)
AZBSD_HASH_FILES=	${.CURDIR:H}/ImageMagick6/files \
		${.CURDIR:H}/ImageMagick7/files

post-fetch:
	@${SETENV} ${AZBSD_ENV} ${AZBSD_IM_ENV} ${SH} ${AZBSD_TOOLS}/imagemagick-build.sh --fetch imagemagick6

do-build:
	@cd ${WRKDIR} && ${SETENV} ${AZBSD_ENV} ${AZBSD_IM_ENV} ${SH} ${AZBSD_TOOLS}/imagemagick-build.sh imagemagick6

do-install:
	@${AZBSD_COPY_STAGE}

post-install:
	@${AZBSD_PLIST}

.include <bsd.port.mk>
