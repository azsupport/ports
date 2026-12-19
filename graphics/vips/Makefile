# graphics/vips: libvips of azsupport/ports in the place of the official
# graphics/vips (aZ, 11.11.2026: for a Lua script of nginx that converts images on
# the fly). One set of formats, aZ's: JPEG (mozjpeg), PNG (libpng), WebP,
# HEIC/AVIF (libheif of azbsd: both loaded, AVIF saved with SVT-AV1), GIF (load built
# in, save with cgif and libimagequant), with ICC profiles (lcms2), EXIF (libexif)
# and SIMD (Highway; ORC is the other choice, libvips takes it only without Highway).
# Nothing else of the official options: no TIFF, SVG, PDF, JPEG XL, ImageMagick or
# GraphicsMagick (magickload), FFTW, text (pango, fontconfig), libarchive, OpenEXR,
# OpenJPEG, libraw, Ultra HDR, FITS, Matlab; no SPNG (libvips 8.18 takes it only
# without libpng). For images of the web: not the loaders of Analyze, Radiance and
# PPM, not the deprecated vips7 API, the C++ API, the examples, the static
# library, the manual pages and the translations; no bash and python to run. The
# libraries of our ports, as shared ones (aZ, 10.11.2026: our ports link each
# other's shared libraries): mozjpeg, png, webp, libheif, lcms2, expat and the libintl of
# gettext-runtime of azbsd (their library ports; until 14.12.2026 in /usr/local/azbsd/lib,
# with that run path); glib, libexif, cgif, libimagequant and
# highway of the ports of this tree (devel/glib20, graphics/libexif, graphics/cgif,
# graphics/libimagequant, devel/highway: aZ, 11.11.2026); zlib of the base system.
# pkg-message: VIPS_BLOCK_UNTRUSTED for nginx.
# libvips 8.19.0 (30.11.2026), ahead of the official port (8.18.7): libvips is updated
# here when its new release is out, not after the official port (aZ, 03.12.2026 17:53:
# «vips не жди этого порта, как и ImageMagick и ffmpeg сами обновляем если есть новая
# версия»). Of 8.19 for the formats we build: DoS checks on by default (VIPS_UNLIMITED,
# --vips-unlimited turn them off), APNG in pngload and pngsave, cLLI and CICP metadata,
# the overflow of invert, the margin check of affine, the sums of convi in 128 bits, the
# mutex of the cache invalidation, fail_on passed by thumbnail to the loaders. Its new
# QOI loader and saver are not built (-Dqoi=false: not of the formats of aZ), nor its
# manual pages, translations and tests (-Dman=false -Dpo=false -Dtests=false, options of
# 8.19). No patches of ours.
# Every library through a .pc of the work with only its own headers (the include
# directory of /usr/local has others: GNU iconv.h ...), all by the hints of ldconfig.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	vips
PORTVERSION=	8.19.0
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	graphics
MASTER_SITES=	https://github.com/libvips/libvips/releases/download/v${PORTVERSION}/

MAINTAINER=	github@azsupport.com
COMMENT=	Free image processing system (of azsupport/ports)
WWW=		https://www.libvips.org/ \
		https://github.com/libvips/libvips \
		https://github.com/azsupport/ports

LICENSE=	LGPL21
LICENSE_FILE=	${WRKSRC}/LICENSE

# the libraries of azbsd (their library ports: their interfaces in its hash,
# tools/build.sh) and of the ports of this tree; libintl of devel/gettext-runtime with
# GLib (USE_GNOME=glib20), which the tools link (gettext of glib/gi18n.h)
LIB_DEPENDS=	libcgif.so:graphics/cgif \
		libexif.so:graphics/libexif \
		libexpat.so:textproc/expat2 \
		libheif.so:graphics/libheif \
		libhwy.so:devel/highway \
		libimagequant.so:graphics/libimagequant \
		libjpeg.so:graphics/mozjpeg \
		liblcms2.so:graphics/lcms2 \
		libpng16.so:graphics/png \
		libwebp.so:graphics/webp \
		libwebpdemux.so:graphics/webp \
		libwebpmux.so:graphics/webp

USES=		compiler:c++14-lang cpe gnome meson pkgconfig python:build tar:xz
USE_GNOME=	glib20
USE_LDCONFIG=	yes

BINARY_ALIAS=	python3=${PYTHON_CMD}
MESON_ARGS=	--default-library=shared \
		-Danalyze=false \
		-Dcplusplus=false \
		-Dcpp-docs=false \
		-Ddeprecated=false \
		-Ddocs=false \
		-Dexamples=false \
		-Dintrospection=disabled \
		-Dman=false \
		-Dmodules=disabled \
		-Dnsgif=true \
		-Dpo=false \
		-Dppm=false \
		-Dqoi=false \
		-Dradiance=false \
		-Dtests=false \
		-Dvapi=false \
		-Dcgif=enabled \
		-Dexif=enabled \
		-Dheif=enabled \
		-Dhighway=enabled \
		-Dimagequant=enabled \
		-Djpeg=enabled \
		-Dlcms=enabled \
		-Dpng=enabled \
		-Dwebp=enabled \
		-Dzlib=enabled \
		-Darchive=disabled \
		-Dcfitsio=disabled \
		-Dfftw=disabled \
		-Dfontconfig=disabled \
		-Dheif-module=disabled \
		-Djpeg-xl=disabled \
		-Djpeg-xl-module=disabled \
		-Dmagick=disabled \
		-Dmagick-module=disabled \
		-Dmatio=disabled \
		-Dnifti=disabled \
		-Dopenexr=disabled \
		-Dopenjpeg=disabled \
		-Dopenslide=disabled \
		-Dopenslide-module=disabled \
		-Dorc=disabled \
		-Dpangocairo=disabled \
		-Dpdfium=disabled \
		-Dpoppler=disabled \
		-Dpoppler-module=disabled \
		-Dquantizr=disabled \
		-Draw=disabled \
		-Drsvg=disabled \
		-Dspng=disabled \
		-Dtiff=disabled \
		-Duhdr=disabled
# pkg-config: only the .pc files of the work (pre-configure) and those of the base
# system (zlib)
CONFIGURE_ENV=	PKG_CONFIG_LIBDIR=${WRKDIR}/vips/pc:/usr/libdata/pkgconfig

PLIST_SUB=	PATCH_VERSION=${PORTVERSION:E} \
		VERSION=${PORTVERSION:R}

# <name of the .pc>:<the .pc of azbsd it is made from>:<its libraries> (each also a link in
# vips/lib)
VIPS_AZ_PC=	expat:expat:-lexpat \
		lcms2:lcms2:-llcms2 \
		libheif:libheif:-lheif \
		libjpeg:libjpeg:-ljpeg \
		libpng:libpng16:-lpng16 \
		libwebp:libwebp:-lwebp \
		libwebpdemux:libwebpdemux:-lwebpdemux \
		libwebpmux:libwebpmux:-lwebpmux
# <name of the .pc of the official port>:<its libraries>
VIPS_OFFICIAL_PC=	cgif:-lcgif \
			imagequant:-limagequant \
			libexif:-lexif \
			libhwy:-lhwy

# the headers of each library alone in vips/include, the libraries alone in vips/lib, a
# .pc each in vips/pc with the version (and the flags other than -I) of its real one:
# libjpeg, libpng, libwebp, libheif, lcms2 and expat of azbsd; cgif, libimagequant,
# libexif and highway of their ports; glib, gobject and gio with their own include
# directories (glib-2.0), and libintl.h and libintl.so of devel/gettext-runtime among
# the headers and the libraries: glib/gi18n-lib.h and glib/gi18n.h of GLib include it,
# and the tools (vips, vipsedit ...) call gettext of glib/gi18n.h, libintl_gettext of GNU
# libintl.h: glib-2.0 with -lintl (libvips without NLS: the strings as they are)
pre-configure:
	@${MKDIR} ${WRKDIR}/vips/include ${WRKDIR}/vips/lib ${WRKDIR}/vips/pc
	@${LN} -sf ${LOCALBASE}/include/expat.h ${LOCALBASE}/include/expat_external.h \
		${LOCALBASE}/include/lcms2.h ${LOCALBASE}/include/lcms2_plugin.h \
		${LOCALBASE}/include/libheif \
		${LOCALBASE}/include/jpeglib.h ${LOCALBASE}/include/jconfig.h \
		${LOCALBASE}/include/jmorecfg.h ${LOCALBASE}/include/jerror.h \
		${LOCALBASE}/include/png.h ${LOCALBASE}/include/pngconf.h \
		${LOCALBASE}/include/pnglibconf.h ${LOCALBASE}/include/webp \
		${LOCALBASE}/include/cgif.h ${LOCALBASE}/include/libimagequant.h \
		${LOCALBASE}/include/libexif ${LOCALBASE}/include/hwy \
		${LOCALBASE}/include/libintl.h ${WRKDIR}/vips/include/
	@${LN} -sf ${LOCALBASE}/lib/libcgif.so ${LOCALBASE}/lib/libimagequant.so \
		${LOCALBASE}/lib/libexif.so ${LOCALBASE}/lib/libhwy.so \
		${LOCALBASE}/lib/libglib-2.0.so ${LOCALBASE}/lib/libgobject-2.0.so \
		${LOCALBASE}/lib/libgio-2.0.so ${LOCALBASE}/lib/libintl.so \
		${VIPS_AZ_PC:C/.*://:S/^-l//:@l@${LOCALBASE}/lib/lib${l}.so@} ${WRKDIR}/vips/lib/
.for e in ${VIPS_AZ_PC}
	@r=${LOCALBASE}/libdata/pkgconfig/${e:C/^[^:]*://:C/:.*//}.pc; \
	v="$$(PKG_CONFIG_LIBDIR=${LOCALBASE}/libdata/pkgconfig:/usr/libdata/pkgconfig pkgconf --modversion $$r)" && \
	o="$$(PKG_CONFIG_LIBDIR=${LOCALBASE}/libdata/pkgconfig:/usr/libdata/pkgconfig pkgconf --cflags-only-other $$r)" && \
	${PRINTF} '%s\n' 'Name: ${e:C/:.*//}' 'Description: ${e:C/:.*//} of azbsd' "Version: $$v" \
		'Libs: -L${WRKDIR}/vips/lib ${e:C/.*://}' "Cflags: -I${WRKDIR}/vips/include $$o" \
		> ${WRKDIR}/vips/pc/${e:C/:.*//}.pc
.endfor
.for e in ${VIPS_OFFICIAL_PC}
	@r=${LOCALBASE}/libdata/pkgconfig/${e:C/:.*//}.pc; \
	v="$$(PKG_CONFIG_LIBDIR=${LOCALBASE}/libdata/pkgconfig:/usr/libdata/pkgconfig pkgconf --modversion $$r)" && \
	o="$$(PKG_CONFIG_LIBDIR=${LOCALBASE}/libdata/pkgconfig:/usr/libdata/pkgconfig pkgconf --cflags-only-other $$r)" && \
	${PRINTF} '%s\n' 'Name: ${e:C/:.*//}' 'Description: ${e:C/:.*//} of the official port' "Version: $$v" \
		'Libs: -L${WRKDIR}/vips/lib ${e:C/.*://}' "Cflags: -I${WRKDIR}/vips/include $$o" \
		> ${WRKDIR}/vips/pc/${e:C/:.*//}.pc
.endfor
	@v="$$(PKG_CONFIG_LIBDIR=${LOCALBASE}/libdata/pkgconfig:/usr/libdata/pkgconfig pkgconf --modversion glib-2.0)" && \
	g='-I${LOCALBASE}/include/glib-2.0 -I${LOCALBASE}/lib/glib-2.0/include' && \
	${PRINTF} '%s\n' 'bindir=${LOCALBASE}/bin' 'glib_genmarshal=$${bindir}/glib-genmarshal' \
		'gobject_query=$${bindir}/gobject-query' 'glib_mkenums=$${bindir}/glib-mkenums' \
		'Name: GLib' 'Description: glib of the official port' "Version: $$v" \
		'Libs: -L${WRKDIR}/vips/lib -lglib-2.0 -lintl' "Cflags: $$g" > ${WRKDIR}/vips/pc/glib-2.0.pc && \
	${PRINTF} '%s\n' 'bindir=${LOCALBASE}/bin' 'glib_genmarshal=$${bindir}/glib-genmarshal' \
		'gobject_query=$${bindir}/gobject-query' 'glib_mkenums=$${bindir}/glib-mkenums' \
		'Name: GObject' 'Description: gobject of the official port' "Version: $$v" 'Requires: glib-2.0' \
		'Libs: -L${WRKDIR}/vips/lib -lgobject-2.0' "Cflags: $$g" > ${WRKDIR}/vips/pc/gobject-2.0.pc && \
	${PRINTF} '%s\n' 'bindir=${LOCALBASE}/bin' 'glib_compile_resources=$${bindir}/glib-compile-resources' \
		'gdbus_codegen=$${bindir}/gdbus-codegen' \
		'Name: GIO' 'Description: gio of the official port' "Version: $$v" 'Requires: glib-2.0 gobject-2.0' \
		'Libs: -L${WRKDIR}/vips/lib -lgio-2.0' "Cflags: $$g" > ${WRKDIR}/vips/pc/gio-2.0.pc

.include <bsd.port.mk>
