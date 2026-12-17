# graphics/graphicsmagick: the GraphicsMagick of azsupport/ports in the place of
# the official graphics/GraphicsMagick (azbsd/azbsd/Makefile.common), the package
# graphicsmagick (graphics/GraphicsMagick and the package GraphicsMagick until 17.12.2026,
# when the ports of this tree were named in lower case (aZ, 08.12.2026 17:56, 18:05)),
# built as our ImageMagick 7: bin/gm with only the formats of our ImageMagick
# (files/graphicsmagick.conf: which, and how the coders not registered take the
# place of a policy, which GraphicsMagick does not have), linking its shared
# libGraphicsMagick.so and libGraphicsMagickWand.so in /usr/local/lib (with
# GraphicsMagick-config in /usr/local/bin, where the official port has them), which the PHP
# module gmagick links too (--with-gmagick=/usr/local; the libraries with the
# symbol prefix Gm on every name they export, files/graphicsmagick-symbol-prefix.patch
# too: most of their names are those of ImageMagick otherwise, and imagick and gmagick
# load into one PHP).
# tools/graphicsmagick-build.sh makes the official port of the pinned commit (its
# distfiles, distinfo and patches; fetched in post-fetch), narrows its coders and
# builds it shared against the shared libraries of azbsd in /usr/local/lib (their library
# ports, by the hints of ldconfig; our ports link each other's shared libraries: aZ,
# 10.11.2026). Until 14.12.2026 its libraries were in /usr/local/azbsd (with its run path),
# and it built static libraries too, against the static tree of azbsd/azbsd (frozen: aZ,
# 14.12.2026 12:42), for the static gmagick of PHP built on a server.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	graphicsmagick
PORTVERSION=	1.3.50
PORTEPOCH=	1
CATEGORIES=	graphics
# the release of the take line of files/graphicsmagick.conf (before the port's), a distfile of
# this port (in DISTDIR/azbsd: DIST_SUBDIR of Makefile.common), so that the framework fetches it
# on every build host, checks it against distinfo (the SHA-256 of the line) and keeps it in the
# distfiles, and tools/graphicsmagick-build.sh takes it from there (AZBSD_TAKE_DISTFILES); until
# 15.12.2026 the script fetched it into its work directory at each build, kept nowhere. Not
# extracted (EXTRACT_ONLY). Without a take line: the distfiles of the official port (its make
# fetch in post-fetch)
MASTER_SITES=	https://downloads.sourceforge.net/project/graphicsmagick/graphicsmagick/${PORTVERSION}/
# the name of the release of GraphicsMagick, not that of the package
DISTFILES=	GraphicsMagick-${PORTVERSION}.tar.xz

COMMENT=	GraphicsMagick for the video sites (gm), and its libraries for gmagick
WWW=		https://graphicsmagick.sourceforge.io/ \
		https://github.com/azsupport/ports

LICENSE=	MIT

# the libraries of azbsd gm and the shared libraries link (their NEEDED), those of the
# library ports (their interfaces in its hash, tools/build.sh)
LIB_DEPENDS=	libfreetype.so:print/freetype2 \
		libheif.so:graphics/libheif \
		libjpeg.so:graphics/mozjpeg \
		liblcms2.so:graphics/lcms2 \
		libpng16.so:graphics/png \
		libwebp.so:graphics/webp \
		libzip.so:archivers/libzip

USES=		gmake pkgconfig

# the official packages in both flavors have the same files (GraphicsMagick the name of
# this one until 17.12.2026 too)
CONFLICTS_INSTALL=	GraphicsMagick GraphicsMagick-nox11

# the official port of the same software, in the directory of its name in capitals (this
# one graphics/graphicsmagick since 17.12.2026), against which this one is compared and whose
# commits and vulnerability entries are reviewed for it (the tools of azsupport/azsupport:
# tools/ports-fresh.py, tools/db); nothing of the build reads it
AZBSD_TWIN=	graphics/GraphicsMagick

NO_WRKSUBDIR=	yes
EXTRACT_ONLY=

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.common"

AZBSD_GM_ENV=	AZBSD_GM_CONF=${FILESDIR}/graphicsmagick.conf

post-fetch:
	@${SETENV} ${AZBSD_ENV} ${AZBSD_GM_ENV} ${SH} ${AZBSD_TOOLS}/graphicsmagick-build.sh --fetch

do-build:
	@cd ${WRKDIR} && ${SETENV} ${AZBSD_ENV} ${AZBSD_GM_ENV} ${SH} ${AZBSD_TOOLS}/graphicsmagick-build.sh

do-install:
	@${AZBSD_COPY_STAGE}

post-install:
	@${AZBSD_PLIST}

.include <bsd.port.mk>
