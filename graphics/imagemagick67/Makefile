# graphics/imagemagick67: the programs of ImageMagick 6 and 7 of azsupport/ports in
# one package (aZ, 14.11.2026), as ImageMagick6 and ImageMagick7 were side by side
# before; the package imagemagick67 (graphics/ImageMagick67 and the package ImageMagick67
# until 08.12.2026, when aZ named the ports of this tree in lower case: 17:56, 18:05):
# ImageMagick 7 as in graphics/imagemagick7 (bin/magick and the usual names
# linked to it), ImageMagick 6 as in graphics/imagemagick6 with a 6 at the end of the
# name of every program (convert6, identify6, mogrify6, composite6...: AZSUPPORT_IM6_SUFFIX=6
# of tools/imagemagick-build.sh). Their libraries, headers, configuration and
# policy are the packages libimagemagick6 and libimagemagick7, which it depends on;
# the conf and the policy of graphics/imagemagick7/files, the patches of
# graphics/imagemagick6/files. It conflicts with imagemagick6 and imagemagick7 (their
# programs). The script builds each ImageMagick into a stage of its own (it starts
# the stage of the one it builds anew); the package has the programs of both
# (AZSUPPORT_IM_PART=bin).
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	imagemagick
IM6_VERSION=	6.9.13-62
IM7_VERSION=	7.1.2-37
# both releases (the take lines of imagemagick.conf), ImageMagick 7 first: a new
# release of either gives a higher version
PORTVERSION=	${IM7_VERSION:S/-/./}.${IM6_VERSION:S/-/./}
CATEGORIES=	graphics
MASTER_SITES=	https://download.imagemagick.org/archive/releases/ \
		https://ftp.acc.umu.se/mirror/imagemagick.org/ftp/releases/ \
		https://mirror.dogado.de/imagemagick/releases/
PKGNAMESUFFIX=	67
# the names of the releases of ImageMagick, not that of the package
DISTFILES=	ImageMagick-${IM6_VERSION}.tar.xz ImageMagick-${IM7_VERSION}.tar.xz

COMMENT=	ImageMagick 7 (magick) and 6 (convert6, identify6, ...) for the video sites
WWW=		https://imagemagick.org/ \
		https://legacy.imagemagick.org/ \
		https://github.com/azsupport/ports

# the licence name of build-az.sh
LICENSE=	ImageMagick
LICENSE_NAME=	ImageMagick License
LICENSE_TEXT=	The licences are in share/licenses/ImageMagick6/ of libimagemagick6 and share/licenses/ImageMagick7/ of libimagemagick7
LICENSE_PERMS=	dist-mirror dist-sell pkg-mirror pkg-sell auto-accept

# the programs run with the libraries of libimagemagick6 and libimagemagick7 (also
# when the build checks them)
BUILD_DEPENDS=	${AZSUPPORT_PREFIX}/lib/libheif.so:azsupport/azsupport \
		${AZSUPPORT_PREFIX}/lib/libMagickWand-6.so:graphics/libimagemagick6 \
		${AZSUPPORT_PREFIX}/lib/libMagickWand-7.so:graphics/libimagemagick7
RUN_DEPENDS=	${AZSUPPORT_PREFIX}/lib/libheif.so:azsupport/azsupport \
		${AZSUPPORT_PREFIX}/lib/libMagickWand-6.so:graphics/libimagemagick6 \
		${AZSUPPORT_PREFIX}/lib/libMagickWand-7.so:graphics/libimagemagick7
AZSUPPORT_HASH_LIBS=	fontconfig freetype2 lcms2 mozjpeg png webp

USES=		gmake perl5 pkgconfig
USE_PERL5=	build

# imagemagick6 and imagemagick7 have its programs, the official packages in both
# flavors too; ImageMagick67 its own package until 08.12.2026
CONFLICTS_INSTALL=	imagemagick6 ImageMagick6 ImageMagick6-nox11 imagemagick7 \
			ImageMagick7 ImageMagick7-nox11 ImageMagick67

NO_WRKSUBDIR=	yes
EXTRACT_ONLY=

.include "${.CURDIR:H:H}/azsupport/azsupport/Makefile.common"

AZSUPPORT_IM_ENV=	AZSUPPORT_IM_CONF=${.CURDIR:H}/imagemagick7/files/imagemagick.conf AZSUPPORT_IM_PART=bin
# what tools/imagemagick-build.sh reads of the other ports: the conf and the policy
# of graphics/imagemagick7, the patches of graphics/imagemagick6 (in its azsupport_hash,
# tools/build.sh, so that a change of them builds it again)
AZSUPPORT_HASH_FILES=	${.CURDIR:H}/imagemagick6/files \
		${.CURDIR:H}/imagemagick7/files

post-fetch:
.for im in imagemagick6 imagemagick7
	@${SETENV} ${AZSUPPORT_ENV} ${AZSUPPORT_IM_ENV} ${SH} ${AZSUPPORT_TOOLS}/imagemagick-build.sh --fetch ${im}
.endfor

do-build:
	@cd ${WRKDIR} && ${SETENV} ${AZSUPPORT_ENV} ${AZSUPPORT_IM_ENV} AZSUPPORT_STAGEDIR=${AZSUPPORT_STAGEDIR}6 \
		AZSUPPORT_IM6_SUFFIX=6 ${SH} ${AZSUPPORT_TOOLS}/imagemagick-build.sh imagemagick6
	@cd ${WRKDIR} && ${SETENV} ${AZSUPPORT_ENV} ${AZSUPPORT_IM_ENV} AZSUPPORT_STAGEDIR=${AZSUPPORT_STAGEDIR}7 \
		${SH} ${AZSUPPORT_TOOLS}/imagemagick-build.sh imagemagick7

do-install:
	@${MKDIR} ${STAGEDIR}
.for v in 6 7
	@(cd ${AZSUPPORT_STAGEDIR}${v} && ${TAR} -cf - .) | (cd ${STAGEDIR} && ${TAR} -xpf -)
.endfor

post-install:
	@${AZSUPPORT_PLIST}

.include <bsd.port.mk>
