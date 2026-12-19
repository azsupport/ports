# converters/libiconv-static of azsupport/ports: the GNU libiconv of converters/libiconv (the same release,
# distfile and patches: azbsd/azbsd/files/deps/libiconv-<version>, and the fixes of the post-patch of the
# official port, as tools/azbsd-build.sh takes them for converters/libiconv) as the static libiconv.a, PIC, with
# its headers, in a directory of its own (lib/libiconv-static, include/libiconv-static), for ports-mgmt/pkg
# alone: libarchive.a of archivers/libarchive, which pkg links in, converts the character sets with the iconv of
# this tree (aZ, 14.12.2026 05:41: «да» to «iconv наш, без LZO, без программ?»; the static archive of the
# package azbsd until then, frozen since 14.12.2026 12:42). A package to build with, not for the servers: no port
# depends on it to run, and the package pkg depends on no package; the shared libiconv of the servers is that
# of converters/libiconv. A new release of libiconv in azbsd/azbsd/files/deps.conf comes here too: PORTVERSION and
# distinfo as converters/libiconv has them. Built by GCC 16 of this tree (AZBSD_USES=azgcc), as converters/libiconv
# (AZBSD_LIB_CC=gcc16: GCC 16 at least 2 % faster in the measure of the libraries, the decision of libiconv in
# tests/ports/compiler/ports.tsv of azsupport/azsupport).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libiconv
PORTVERSION=	1.19.1
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	converters devel
MASTER_SITES=	GNU/libiconv \
		https://ftpmirror.gnu.org/libiconv/
PKGNAMESUFFIX=	-static
DIST_SUBDIR=	azbsd

MAINTAINER=	github@azsupport.com
COMMENT=	Static GNU libiconv to build ports-mgmt/pkg with (of azsupport/ports)
WWW=		https://www.gnu.org/software/libiconv/ \
		https://github.com/azsupport/ports

LICENSE=	LGPL21+
LICENSE_FILE=	${WRKSRC}/COPYING.LIB

USES=		libtool
AZBSD_USES=	azgcc

# the patches of converters/libiconv (tools/azbsd-build.sh: the PATCHDIR of its take line)
EXTRA_PATCHES=	${.CURDIR:H:H}/azbsd/azbsd/files/deps/libiconv-${PORTVERSION}

GNU_CONFIGURE=	yes
CONFIGURE_ARGS=	--disable-nls \
		--disable-shared \
		--enable-extra-encodings \
		--enable-static \
		--includedir=${PREFIX}/include/libiconv-static \
		--libdir=${PREFIX}/lib/libiconv-static \
		--with-pic \
		am_cv_func_iconv=no
MAKE_JOBS_UNSAFE=	yes

# the post-patch of the official converters/libiconv, which the make patch of tools/azbsd-build.sh runs for
# converters/libiconv
post-patch:
	@${REINPLACE_CMD} -e 's:ei_ksc5601:ei_euc_kr:g' ${WRKSRC}/lib/aliases.h
	@${REINPLACE_CMD} -e 's:gawk:awk:g' ${WRKSRC}/configure \
		${WRKSRC}/libcharset/configure

# of what make install put into the stage, the archives and the headers stay (not the program iconv, its manual
# pages and documents, the .la files); the archives without debug (strip -g keeps the symbols a link needs)
post-install:
	${RM} -r ${STAGEDIR}${PREFIX}/bin ${STAGEDIR}${PREFIX}/share ${STAGEDIR}${PREFIX}/lib/libiconv-static/*.la
	${STRIP_CMD} -g ${STAGEDIR}${PREFIX}/lib/libiconv-static/libcharset.a \
		${STAGEDIR}${PREFIX}/lib/libiconv-static/libiconv.a

.include <bsd.port.mk>
