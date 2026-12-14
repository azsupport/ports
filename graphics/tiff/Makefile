# graphics/tiff: libtiff of azsupport/ports in the place of the official graphics/tiff,
# for the libvips of net-im/rocketchat8 (sharp; aZ, 18.11.2026 16:02: «да конечно» —
# the libraries sharp needs that we do not have as ports of this tree become ours,
# shared, with the options of sharp-libvips). The library alone, as sharp-libvips
# builds it: JPEG (mozjpeg of azbsd), Deflate (zlib of the base system) and WebP (of azbsd);
# no JBIG, LERC, libdeflate, LZMA, ZSTD, old JPEG, PixarLog, OpenGL, C++ library,
# tools, contrib, documents, tests, MDI. LTO (aZ, 18.11.2026 12:29).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	tiff
DISTVERSION=	4.7.2
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	graphics
MASTER_SITES=	https://download.osgeo.org/libtiff/

MAINTAINER=	github@azsupport.com
COMMENT=	Library routines for working with TIFF images (of azsupport/ports)
WWW=		http://www.simplesystems.org/libtiff/ \
		https://github.com/azsupport/ports

LICENSE=	BSD3CLAUSE
LICENSE_FILE=	${WRKSRC}/LICENSE.md

USES=		cmake cpe pathfix pkgconfig tar:xz
CPE_PRODUCT=	libtiff
PATHFIX_CMAKELISTSTXT=	PkgConfig.cmake
USE_LDCONFIG=	yes
WITH_LTO=	yes

CMAKE_ON=	CMAKE_DISABLE_FIND_PACKAGE_GLUT \
		CMAKE_DISABLE_FIND_PACKAGE_OpenGL \
		jpeg \
		webp \
		zlib
CMAKE_OFF=	jbig \
		lerc \
		libdeflate \
		lzma \
		mdi \
		old-jpeg \
		pixarlog \
		tiff-contrib \
		tiff-cxx \
		tiff-docs \
		tiff-opengl \
		tiff-tests \
		tiff-tools \
		zstd
CMAKE_ARGS=	-DCMath_HAVE_LIBC_POW=1

# mozjpeg and WebP of azbsd (their library ports: their interfaces in its hash,
# tools/build.sh)
LIB_DEPENDS+=	libjpeg.so:graphics/mozjpeg \
		libwebp.so:graphics/webp

# the codecs CMake found, not ones it left out without a word: JPEG and WebP of azbsd, zlib
post-install:
	@n="$$(/usr/bin/readelf -d ${STAGEDIR}${PREFIX}/lib/libtiff.so.6 | ${GREP} NEEDED)"; \
	for l in libjpeg libwebp libz; do \
		echo "$$n" | ${GREP} -q "\[$$l\." || { ${ECHO_MSG} "libtiff: no $$l ($$n)"; exit 1; }; \
	done
	@rp="$$(/usr/bin/readelf -d ${STAGEDIR}${PREFIX}/lib/libtiff.so.6 | ${SED} -n 's/.*[Ll]ibrary r[a-z]*path: \[\(.*\)\].*/\1/p')"; \
	case "$$rp" in "" | "${LOCALBASE}/lib") ;; *) ${ECHO_MSG} "libtiff: the run path $$rp (none but ${LOCALBASE}/lib)"; exit 1 ;; esac

.include <bsd.port.mk>
