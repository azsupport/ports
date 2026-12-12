# archivers/zstd of azsupport/ports: the official port (freebsd-ports main ad05879e, 12.12.2026), Zstandard
# 1.6.0, the release of the bundled curl of azsupport (azsupport/azsupport/files/curl-deps.conf), the shared
# libzstd of our packages in the place of the one of the package azsupport (aZ, 12.12.2026 20:04: brotli and
# zstd ports of their own, «да, выноси в порты», so that security/openssl, which the libraries of azsupport are
# to link, takes them with no cycle). The libzstd.a of the static tree of azsupport stays there (PHP built on a
# server). Its library in ${LOCALBASE}/lib with the hints of ldconfig: no run path. The changes:
# - the cc of the base system (AZSUPPORT_CLANG=base, Mk/bsd.overlay.mk), the clang 19 of FreeBSD 15.1, as the
#   libzstd of azsupport had it: clang 23 and GCC 16 decompress 10-14 % slower (prog-bench run 45894859965,
#   docs/compiler-choice/decision.md of azsupport/azsupport, rule 3);
# - LEGACY on: the frames of zstd 0.5 to 0.7 decoded, as the libzstd of azsupport did;
# - LZ4 on, as the official default: the zstd program reads and writes .lz4 with the liblz4 of
#   archivers/liblz4 of this tree (aZ, 12.12.2026 23:10: «выносим в отдельный порт»; the liblz4 of the
#   package azsupport, which links this libzstd, would have been a cycle);
# - the revision of the build (AZSUPPORT_STAMP), and the flags and protections of the ports of this tree.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	zstd
PORTVERSION=	1.6.0
PORTREVISION=	${AZSUPPORT_STAMP:U0}
CATEGORIES=	archivers
MASTER_SITES=	https://github.com/meta/zstd/releases/download/v${PORTVERSION}/

MAINTAINER=	github@azsupport.com
COMMENT=	Fast real-time compression algorithm (of azsupport/ports)
WWW=		https://meta.github.io/zstd/ \
		https://github.com/meta/zstd \
		https://github.com/azsupport/ports

LICENSE=	BSD3CLAUSE GPLv2
LICENSE_COMB=	dual
LICENSE_FILE_BSD3CLAUSE=${WRKSRC}/LICENSE
LICENSE_FILE_GPLv2=	${WRKSRC}/COPYING

USES=		cpe gmake localbase:ldflags tar:zst
# the cc of the base system (Mk/bsd.overlay.mk), before bsd.port.pre.mk
AZSUPPORT_CLANG=	base

ALL_TARGET=	default
BINARY_ALIAS=	gmd5sum=md5sum
CFLAGS+=	-fPIC
MAKE_ENV=	INSTALL_DATA="${INSTALL_DATA}" \
		INSTALL_MAN="${INSTALL_MAN}" \
		INSTALL_PROGRAM="${INSTALL_PROGRAM}" \
		INSTALL_SCRIPT="${INSTALL_SCRIPT}" \
		V=1
TEST_TARGET=	check
USE_LDCONFIG=	yes

PLIST_SUB=	BUILD_TYPE=${BUILD_TYPE:tl} \
		PORTVERSION=${PORTVERSION}
SUB_FILES=	zstdConfigVersion.cmake \
		zstdTargets_shared-BUILD_TYPE.cmake \
		zstdTargets_static-BUILD_TYPE.cmake
SUB_LIST=	BUILD_TYPE=${BUILD_TYPE} \
		BUILD_TYPE_CAPS=${BUILD_TYPE:tu} \
		PORTVERSION=${PORTVERSION}

CPE_VENDOR=	facebook
CPE_PRODUCT=	zstandard

BUILD_TYPE=	${defined(WITH_DEBUG) :?Debug:Release}

OPTIONS_DEFINE=	LEGACY LZ4 OPTIMIZED_CFLAGS
OPTIONS_DEFAULT=LEGACY LZ4 OPTIMIZED_CFLAGS
LEGACY_DESC=	Decoding of legacy v0.5-v0.7 formats

LEGACY_MAKE_ARGS=	ZSTD_LEGACY_SUPPORT=5
LEGACY_MAKE_ARGS_OFF=	ZSTD_LEGACY_SUPPORT=0
LZ4_LIB_DEPENDS=	liblz4.so:archivers/liblz4
LZ4_MAKE_ARGS=		HAVE_LZ4=1
LZ4_MAKE_ARGS_OFF=	HAVE_LZ4=0
OPTIMIZED_CFLAGS_VARS=	CFLAGS+=-O3

post-install:
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/cmake/zstd
	${MV} ${WRKDIR}/zstdTargets_shared-BUILD_TYPE.cmake ${WRKDIR}/zstdTargets_shared-${BUILD_TYPE:tl}.cmake
	${MV} ${WRKDIR}/zstdTargets_static-BUILD_TYPE.cmake ${WRKDIR}/zstdTargets_static-${BUILD_TYPE:tl}.cmake
	${INSTALL_DATA} ${FILESDIR}/*.cmake ${WRKDIR}/*.cmake ${STAGEDIR}${PREFIX}/lib/cmake/zstd/
	${LN} -s zstd.1.gz ${STAGEDIR}${PREFIX}/share/man/man1/zstdmt.1.gz

.include <bsd.port.mk>
