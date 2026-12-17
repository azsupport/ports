# graphics/imagemagick67: the programs of ImageMagick 6 and 7 of azsupport/ports in
# one package (aZ, 14.11.2026), as ImageMagick6 and ImageMagick7 were side by side
# before; the package imagemagick67 (graphics/ImageMagick67 and the package ImageMagick67
# until 17.12.2026, when the ports of this tree were named in lower case (aZ, 08.12.2026 17:56, 18:05)):
# ImageMagick 7 as in graphics/imagemagick7 (bin/magick and the usual names
# linked to it), ImageMagick 6 as in graphics/imagemagick6 with a 6 at the end of the
# name of every program (convert6, identify6, mogrify6, composite6...: AZBSD_IM6_SUFFIX=6
# of tools/imagemagick-build.sh). Their libraries, headers, configuration and
# policy are the packages libimagemagick6 and libimagemagick7, which it depends on;
# the conf and the policy of graphics/imagemagick7/files, the patches of
# graphics/imagemagick6/files. It conflicts with imagemagick6 and imagemagick7 (their
# programs). The script builds each ImageMagick into a stage of its own (it starts
# the stage of the one it builds anew); the package has the programs of both
# (AZBSD_IM_PART=bin).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	imagemagick
IM6_VERSION=	6.9.13-63
IM7_VERSION=	7.1.2-38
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
# when the build checks them); the libraries of azbsd they link (their NEEDED), those of
# the library ports (their interfaces in its hash, tools/build.sh), fontconfig among them
LIB_DEPENDS=	libfontconfig.so:x11-fonts/fontconfig \
		libfreetype.so:print/freetype2 \
		libheif.so:graphics/libheif \
		libjpeg.so:graphics/mozjpeg \
		liblcms2.so:graphics/lcms2 \
		libpng16.so:graphics/png \
		libwebp.so:graphics/webp \
		libMagickWand-6.so:graphics/libimagemagick6 \
		libMagickWand-7.so:graphics/libimagemagick7

USES=		gmake perl5 pkgconfig
USE_PERL5=	build

# imagemagick6 and imagemagick7 have its programs, the official packages in both
# flavors too; ImageMagick67 the name of this one until 17.12.2026
CONFLICTS_INSTALL=	imagemagick6 ImageMagick6 ImageMagick6-nox11 imagemagick7 \
			ImageMagick7 ImageMagick7-nox11 ImageMagick67

NO_WRKSUBDIR=	yes
EXTRACT_ONLY=

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.common"

AZBSD_IM_ENV=	AZBSD_IM_CONF=${.CURDIR:H}/imagemagick7/files/imagemagick.conf AZBSD_IM_PART=bin
# what tools/imagemagick-build.sh reads of the other ports: the conf and the policy
# of graphics/imagemagick7, the patches of graphics/imagemagick6 (in its azbsd_hash,
# tools/build.sh, so that a change of them builds it again)
AZBSD_HASH_FILES=	${.CURDIR:H}/imagemagick6/files \
		${.CURDIR:H}/imagemagick7/files

post-fetch:
.for im in imagemagick6 imagemagick7
	@${SETENV} ${AZBSD_ENV} ${AZBSD_IM_ENV} ${SH} ${AZBSD_TOOLS}/imagemagick-build.sh --fetch ${im}
.endfor

do-build:
	@cd ${WRKDIR} && ${SETENV} ${AZBSD_ENV} ${AZBSD_IM_ENV} AZBSD_STAGEDIR=${AZBSD_STAGEDIR}6 \
		AZBSD_IM6_SUFFIX=6 ${SH} ${AZBSD_TOOLS}/imagemagick-build.sh imagemagick6
	@cd ${WRKDIR} && ${SETENV} ${AZBSD_ENV} ${AZBSD_IM_ENV} AZBSD_STAGEDIR=${AZBSD_STAGEDIR}7 \
		${SH} ${AZBSD_TOOLS}/imagemagick-build.sh imagemagick7

do-install:
	@${MKDIR} ${STAGEDIR}
.for v in 6 7
	@(cd ${AZBSD_STAGEDIR}${v} && ${TAR} -cf - .) | (cd ${STAGEDIR} && ${TAR} -xpf -)
.endfor

post-install:
	@${AZBSD_PLIST}

.include <bsd.port.mk>
