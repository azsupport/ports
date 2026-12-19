# graphics/imagemagick7: the programs of the ImageMagick 7 of azsupport/ports in the
# place of the official graphics/ImageMagick7 (azbsd/azbsd/Makefile.common), the package
# imagemagick7 (graphics/ImageMagick7 and the package ImageMagick7 until 17.12.2026,
# when the ports of this tree were named in lower case (aZ, 08.12.2026 17:56, 18:05)):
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
# The conf and the policy here are those of graphics/imagemagick6, imagemagick67,
# libimagemagick6 and libimagemagick7 too. It conflicts with imagemagick6 and
# imagemagick67 (aZ, 14.11.2026), whose ImageMagick 7 is this one.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	imagemagick
DISTVERSION=	7.1.2-38
CATEGORIES=	graphics
# the take line of files/imagemagick.conf (the release before the port's)
MASTER_SITES=	https://download.imagemagick.org/archive/releases/ \
		https://ftp.acc.umu.se/mirror/imagemagick.org/ftp/releases/ \
		https://mirror.dogado.de/imagemagick/releases/
PKGNAMESUFFIX=	7
# the name of the release of ImageMagick, not that of the package
DISTNAME=	ImageMagick-${DISTVERSION}
DISTFILES=	${DISTNAME}.tar.xz

COMMENT=	ImageMagick 7 for the video sites (magick, convert, identify, ...)
WWW=		https://imagemagick.org/ \
		https://github.com/azsupport/ports

# the licence name of build-az.sh
LICENSE=	ImageMagick
LICENSE_NAME=	ImageMagick License
LICENSE_TEXT=	The licence is in share/licenses/ImageMagick7/LICENSE of libimagemagick7
LICENSE_PERMS=	dist-mirror dist-sell pkg-mirror pkg-sell auto-accept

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

# the official packages in both flavors have the same files (ImageMagick7 the name of
# this one until 17.12.2026 too); imagemagick6 and the official ImageMagick6 the same
# names of the programs, imagemagick67 these files (aZ, 14.11.2026: none of the three
# with another); ImageMagick67 the package of imagemagick67 until 17.12.2026
CONFLICTS_INSTALL=	ImageMagick7 ImageMagick7-nox11 imagemagick6 ImageMagick6 \
			ImageMagick6-nox11 imagemagick67 ImageMagick67

# the official port of the same software, in the directory of its name in capitals (this
# one graphics/imagemagick7 since 17.12.2026), against which this one is compared and whose
# commits and vulnerability entries are reviewed for it (the tools of azsupport/azsupport:
# tools/ports-fresh.py, tools/db); nothing of the build reads it
AZBSD_TWIN=	graphics/ImageMagick7

NO_WRKSUBDIR=	yes
EXTRACT_ONLY=

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.common"

AZBSD_IM_ENV=	AZBSD_IM_CONF=${.CURDIR:H}/imagemagick7/files/imagemagick.conf AZBSD_IM_PART=bin

post-fetch:
	@${SETENV} ${AZBSD_ENV} ${AZBSD_IM_ENV} ${SH} ${AZBSD_TOOLS}/imagemagick-build.sh --fetch imagemagick7

do-build:
	@cd ${WRKDIR} && ${SETENV} ${AZBSD_ENV} ${AZBSD_IM_ENV} ${SH} ${AZBSD_TOOLS}/imagemagick-build.sh imagemagick7

do-install:
	@${AZBSD_COPY_STAGE}

post-install:
	@${AZBSD_PLIST}

.include <bsd.port.mk>
