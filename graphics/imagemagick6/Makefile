# graphics/imagemagick6: the programs of the ImageMagick 6 of azsupport/ports in the
# place of the official graphics/ImageMagick6 (azbsd/azbsd/Makefile.common), the package
# imagemagick6 (graphics/ImageMagick6 and the package ImageMagick6 until 17.12.2026,
# when the ports of this tree were named in lower case (aZ, 08.12.2026 17:56, 18:05)):
# bin/convert, identify, mogrify, composite and the others by their usual names (aZ,
# 14.11.2026: without the 6 at the end, which only graphics/imagemagick67 gives them,
# next to ImageMagick 7), with only what the video sites need. Its libraries,
# headers, config scripts, configuration and the policy of azsupport/ports
# (graphics/imagemagick7/files/imagemagick.conf and policy.xml, one copy for all:
# etc/ImageMagick-6/policy.xml) are the package libimagemagick6
# (graphics/libimagemagick6), which it depends on, as imagick6 of PHP does (aZ,
# 14.11.2026: the libraries in packages of their own). tools/imagemagick-build.sh
# makes the official port of the pinned commit with the release of the take line of
# imagemagick.conf (a distfile of this port), applies files/imagemagick6-*.patch,
# builds it against the shared libraries of azbsd in /usr/local/lib (their library ports,
# by the hints of ldconfig: our ports link each other's shared libraries, aZ 10.11.2026)
# and keeps the programs
# (AZBSD_IM_PART=bin). It conflicts with imagemagick7 and imagemagick67 (their files).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	imagemagick
DISTVERSION=	6.9.13-63
PORTEPOCH=	1
CATEGORIES=	graphics
# the take line of imagemagick.conf (the release before the port's)
MASTER_SITES=	https://download.imagemagick.org/archive/releases/ \
		https://ftp.acc.umu.se/mirror/imagemagick.org/ftp/releases/ \
		https://mirror.dogado.de/imagemagick/releases/
PKGNAMESUFFIX=	6
# the name of the release of ImageMagick, not that of the package
DISTNAME=	ImageMagick-${DISTVERSION}
DISTFILES=	${DISTNAME}.tar.xz

COMMENT=	ImageMagick 6 for the video sites (convert, identify, ...)
WWW=		https://legacy.imagemagick.org/ \
		https://github.com/azsupport/ports

# the licence name of build-az.sh
LICENSE=	ImageMagick
LICENSE_NAME=	ImageMagick License
LICENSE_TEXT=	The licence is in share/licenses/ImageMagick6/LICENSE of libimagemagick6
LICENSE_PERMS=	dist-mirror dist-sell pkg-mirror pkg-sell auto-accept

# its libraries: built with the programs, the package has only the programs, which
# run with those of libimagemagick6 (also when the build checks them); the libraries of
# azbsd its shared libraries and its programs link (their NEEDED), those of the library
# ports (their interfaces in its hash, tools/build.sh), fontconfig among them
LIB_DEPENDS=	libfontconfig.so:x11-fonts/fontconfig \
		libfreetype.so:print/freetype2 \
		libheif.so:graphics/libheif \
		libjpeg.so:graphics/mozjpeg \
		liblcms2.so:graphics/lcms2 \
		libpng16.so:graphics/png \
		libwebp.so:graphics/webp \
		libMagickWand-6.so:graphics/libimagemagick6

USES=		gmake perl5 pkgconfig
USE_PERL5=	build

# the official packages in both flavors have the same configuration files (ImageMagick6
# the name of this one until 17.12.2026 too); imagemagick7 and the official ImageMagick7 the
# same names of the programs, imagemagick67 the same files of ImageMagick 6 and those
# names (aZ, 14.11.2026: none of the three with another); ImageMagick67 the package of
# imagemagick67 until 17.12.2026
CONFLICTS_INSTALL=	ImageMagick6 ImageMagick6-nox11 imagemagick7 ImageMagick7 \
			ImageMagick7-nox11 imagemagick67 ImageMagick67

# the official port of the same software, in the directory of its name in capitals (this
# one graphics/imagemagick6 since 17.12.2026), against which this one is compared and whose
# commits and vulnerability entries are reviewed for it (the tools of azsupport/azsupport:
# tools/ports-fresh.py, tools/db); nothing of the build reads it
AZBSD_TWIN=	graphics/ImageMagick6

NO_WRKSUBDIR=	yes
EXTRACT_ONLY=

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.common"

AZBSD_IM_ENV=	AZBSD_IM_CONF=${.CURDIR:H}/imagemagick7/files/imagemagick.conf AZBSD_IM_PART=bin
# the conf (im, take and configure lines of both) and the policy of
# graphics/imagemagick7, one copy for all, which tools/imagemagick-build.sh reads
# for ImageMagick 6 too: in its azbsd_hash (tools/build.sh), so that a change of them
# builds it again
AZBSD_HASH_FILES=	${.CURDIR:H}/imagemagick7/files/imagemagick.conf \
		${.CURDIR:H}/imagemagick7/files/policy.xml

post-fetch:
	@${SETENV} ${AZBSD_ENV} ${AZBSD_IM_ENV} ${SH} ${AZBSD_TOOLS}/imagemagick-build.sh --fetch imagemagick6

do-build:
	@cd ${WRKDIR} && ${SETENV} ${AZBSD_ENV} ${AZBSD_IM_ENV} ${SH} ${AZBSD_TOOLS}/imagemagick-build.sh imagemagick6

do-install:
	@${AZBSD_COPY_STAGE}

post-install:
	@${AZBSD_PLIST}

.include <bsd.port.mk>
