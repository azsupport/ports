# archivers/libarchive of azsupport/ports: libarchive 3.8.11, the release of the official port (the pinned commit),
# for ports-mgmt/pkg, which links its libarchive.a into pkg, pkg-static and libpkg.so.4 with the symbols hidden
# (aZ, 13.12.2026 10:06: «libarchive своим портом на нашем OpenSSL»; 14.12.2026 03:28: «давай так» to «Наш OpenSSL и
# наш libarchive вшиваются внутрь со скрытыми символами»; ports/research/261214-pkg-openssl-libarchive.md of
# azsupport/azsupport): the libarchive 3.8.7 of the base system lacks the fixes of the reader of tar of 3.8.8 to
# 3.8.11, and links the OpenSSL of the base system. The Makefile of the official port with the choices of aZ
# (14.12.2026 05:41: «да» to «iconv наш, без LZO, без программ?»):
# - the OpenSSL of security/openssl (USES=ssl), the zstd of archivers/zstd, the iconv of converters/libiconv (GNU
#   libiconv, USES=iconv:wchar_t of the official port), and liblzma, libbz2 and libz of the base system (this tree has
#   no port of them);
# - not built: lz4 (the libarchive of the base system has none, pkg needs none), xar (libxml2 or expat; the
#   official port with libxml2), LZO (GPL), Nettle, libb2 (BLAKE2 of libarchive itself), the programs bsdtar,
#   bsdcpio, bsdcat and bsdunzip (tar, cpio, unzip and bsdcat of the base system) and the manual pages (those of
#   the library are in the base system);
# - locale_charset() of libcharset not taken: the character set of the locale by nl_langinfo(CODESET) of libc, so
#   that libarchive.a needs libiconv.a alone (the official port does the same without GNU libiconv);
# - libarchive.a in the package too (PIC, the CFLAGS of the ports), beside libarchive.so.13 (the official port
#   --disable-static), as libzstd.a and liblz4.a are in theirs: ports-mgmt/pkg links it with libiconv.a of
#   converters/libiconv-static, libzstd.a of archivers/zstd and the static OpenSSL of security/openssl-static;
#   libarchive.so.13 for what links libarchive (no port of this tree yet: sharp of net-im/rocketchat89 and
#   rocketchat91 takes the libarchive.so.7 of the base system);
# - the clang 23 of the ports (the default of Mk/bsd.overlay.mk): libarchive 3.8.11 by clang 19 of the base system,
#   clang 23 and GCC 16 within the spread on what pkg does with it, 9 rounds (jail.yml 49347521873 of 14.12.2026: the
#   packages of the repository listed and extracted, a package unpacked to tar read, a tree written as pax and as
#   pax with zstd; clang 19 to clang 23 -1.7 % to +1.2 %, GCC 16 +0 % to +6 % against both;
#   ports/research/261214-pkg-static-impl.md of azsupport/azsupport);
# - the revision of the build (AZBSD_STAMP), and the flags and protections of the ports of this tree.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libarchive
DISTVERSION=	3.8.11
PORTREVISION=	${AZBSD_STAMP:U0}
PORTEPOCH=	1
CATEGORIES=	archivers
MASTER_SITES=	https://github.com/${PORTNAME}/${PORTNAME}/releases/download/v${DISTVERSION}/

MAINTAINER=	github@azsupport.com
COMMENT=	Library to create and read several streaming archive formats (of azsupport/ports)
WWW=		https://libarchive.org/ \
		https://github.com/azsupport/ports

LICENSE=	BSD2CLAUSE
LICENSE_FILE=	${WRKSRC}/COPYING

LIB_DEPENDS=	libzstd.so:archivers/zstd

USES=		cpe iconv:wchar_t libtool localbase:ldflags pathfix pkgconfig ssl tar:xz
USE_LDCONFIG=	yes

GNU_CONFIGURE=	yes
CONFIGURE_ARGS=	--disable-bsdcat \
		--disable-bsdcpio \
		--disable-bsdtar \
		--disable-bsdunzip \
		--enable-static \
		--with-openssl \
		--with-zstd \
		--without-bsdxml \
		--without-expat \
		--without-libb2 \
		--without-lz4 \
		--without-lzo2 \
		--without-nettle \
		--without-xml2
CONFIGURE_ENV=	ac_cv_header_localcharset_h=no \
		ac_cv_func_locale_charset=no \
		ac_cv_lib_charset_locale_charset=no

INSTALL_TARGET=	install-strip
TEST_TARGET=	check

# libarchive.so.13.<minor>.<patch>: libtool interface 13 + minor, revision patch, age minor (configure.ac)
PLIST_SUB=	SHLIBVER=13.${DISTVERSION:R:E}.${DISTVERSION:E}

post-install:
	${RM} -r ${STAGEDIR}${PREFIX}/share/man

.include <bsd.port.mk>
