# graphics/ImageMagick7: the programs of the ImageMagick 7 of azsupport/ports in the
# place of the official graphics/ImageMagick7 (azbsd/azbsd/Makefile.common):
# bin/magick and the usual names linked to it, with only what the video sites need
# (files/imagemagick.conf: why, and the options). Its libraries, headers, config
# scripts, configuration and policy (files/policy.xml as etc/ImageMagick-7/policy.xml)
# are the package libimagemagick7 (graphics/libimagemagick7), which it depends on, as
# imagick7 of PHP does (aZ, 14.11.2026: the libraries in packages of their own).
# tools/imagemagick-build.sh makes the official port of the pinned commit with the
# release of the take line of imagemagick.conf (a distfile of this port), builds it
# against the shared libraries of azbsd in /usr/local/lib (their library ports, by the
# hints of ldconfig: our ports link each other's shared libraries, aZ 10.11.2026) and
# keeps the programs (AZBSD_IM_PART=bin).
# The conf and the policy here are those of graphics/ImageMagick6, ImageMagick67,
# libimagemagick6 and libimagemagick7 too. It conflicts with ImageMagick6 and
# ImageMagick67 (aZ, 14.11.2026), whose ImageMagick 7 is this one.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	ImageMagick
DISTVERSION=	7.1.2-37
CATEGORIES=	graphics
# the take line of files/imagemagick.conf (the release before the port's)
MASTER_SITES=	https://download.imagemagick.org/archive/releases/ \
		https://ftp.acc.umu.se/mirror/imagemagick.org/ftp/releases/ \
		https://mirror.dogado.de/imagemagick/releases/
PKGNAMESUFFIX=	7
DISTFILES=	${DISTNAME}.tar.xz

COMMENT=	ImageMagick 7 for the video sites (magick, convert, identify, ...)
WWW=		https://imagemagick.org/ \
		https://github.com/azsupport/ports

# the licence name of build-az.sh, a licence the framework knows (Mk/bsd.licenses.db.mk):
# no LICENSE_NAME, LICENSE_PERMS or LICENSE_TEXT (an error of check-license for a known
# licence); its file, beside its LICENSE and catalog.mk, says it is standard, and the
# LICENSE and NOTICE of ImageMagick are next to it, ImageMagick<6|7>-LICENSE and -NOTICE
# (tools/imagemagick-build.sh)
LICENSE=	ImageMagick

# its libraries: built with the programs, the package has only the programs, which
# run with those of libimagemagick7 (also when the build checks them); the libraries of
# azbsd its shared libraries and magick link (their NEEDED), those of the library ports
# (their interfaces in its hash, tools/build.sh), fontconfig among them
LIB_DEPENDS=	libfontconfig.so:x11-fonts/fontconfig \
		libfreetype.so:print/freetype2 \
		libheif.so:graphics/libheif \
		libjpeg.so:graphics/mozjpeg \
		liblcms2.so:graphics/lcms2 \
		libpng16.so:graphics/png \
		libwebp.so:graphics/webp \
		libMagickWand-7.so:graphics/libimagemagick7

USES=		gmake perl5 pkgconfig
USE_PERL5=	build

# the official package in its other flavor has the same files; ImageMagick6 the
# same names of the programs, ImageMagick67 these files (aZ, 14.11.2026: none of the
# three with another)
CONFLICTS_INSTALL=	ImageMagick7-nox11 ImageMagick6 ImageMagick6-nox11 \
			ImageMagick67

NO_WRKSUBDIR=	yes
EXTRACT_ONLY=

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.common"

AZBSD_IM_ENV=	AZBSD_IM_CONF=${.CURDIR:H}/ImageMagick7/files/imagemagick.conf AZBSD_IM_PART=bin

post-fetch:
	@${SETENV} ${AZBSD_ENV} ${AZBSD_IM_ENV} ${SH} ${AZBSD_TOOLS}/imagemagick-build.sh --fetch imagemagick7

do-build:
	@cd ${WRKDIR} && ${SETENV} ${AZBSD_ENV} ${AZBSD_IM_ENV} ${SH} ${AZBSD_TOOLS}/imagemagick-build.sh imagemagick7

do-install:
	@${AZBSD_COPY_STAGE}

post-install:
	@${AZBSD_PLIST}

.include <bsd.port.mk>
