# devel/uvwasi of azsupport/ports: the official port (its patch of uvwasi.pc,
# pkg-plist, pkg-descr) on the libuv of azbsd, devel/libuv of this tree under the official
# name of its package (aZ, 11.11.2026: the libraries that Node.js bundles as ports of this
# tree; our ports link each other's shared libraries; until 14.12.2026 the libuv of the
# shared tree /usr/local/azbsd, with its run path): the WASI of www/node24.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	uvwasi
PORTVERSION=	0.0.23
PORTREVISION=	${AZBSD_STAMP:U0}
DISTVERSIONPREFIX=	v
CATEGORIES=	devel

MAINTAINER=	github@azsupport.com
COMMENT=	WASI syscall API built atop libuv (of azsupport/ports)
WWW=		https://github.com/nodejs/uvwasi \
		https://github.com/azsupport/ports

LICENSE=	MIT
LICENSE_FILE=	${WRKSRC}/LICENSE

LIB_DEPENDS=	libuv.so:devel/libuv

USES=		cmake:testing
USE_GITHUB=	yes
GH_ACCOUNT=	nodejs

# cmake/FindLIBUV.cmake finds these by find_path and find_library, which take
# the cache variables as they are: the libuv of azbsd (its uv.h and libuv.so); its
# directory may come as the run path of libuvwasi.so (CMAKE_INSTALL_RPATH_USE_LINK_PATH
# of USES=cmake)
CMAKE_ARGS=	-DLIBUV_INCLUDE_DIR=${LOCALBASE}/include \
		-DLIBUV_LIBRARIES=${LOCALBASE}/lib/libuv.so
CMAKE_OFF=	ASAN \
		BUILD_TESTING \
		CODE_COVERAGE \
		UVWASI_DEBUG_LOG
CMAKE_ON=	INSTALL_UVWASI

# libuvwasi.so: the libuv of azbsd, no run path of the shared tree of azbsd of before
# 14.12.2026 (/usr/local/azbsd/lib)
post-install:
	@${READELF} -d ${STAGEDIR}${PREFIX}/lib/libuvwasi.so | ${GREP} -q 'Shared library: \[libuv\.so\.1\]' || \
		{ ${ECHO_MSG} "libuvwasi.so does not link libuv.so.1"; ${FALSE}; }
	@! ${READELF} -d ${STAGEDIR}${PREFIX}/lib/libuvwasi.so | ${GREP} -E -q '(RUNPATH|RPATH).*/azbsd' || \
		{ ${ECHO_MSG} "libuvwasi.so has a run path of /usr/local/azbsd"; ${FALSE}; }

.include <bsd.port.mk>
