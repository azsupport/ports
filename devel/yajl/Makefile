# devel/yajl of azsupport/ports in the place of the official one (its Makefile of the
# pinned commit of tools/build.sh, distinfo, pkg-descr, pkg-plist and files/patch-cmake4):
# YAJL 2.1.0, the JSON parser security/modsecurity3 reads request bodies with (aZ,
# 03.12.2026: ModSecurity for www/nginx-devel), with the fix of CVE-2023-33460 that the
# official port has not (files/patch-src_yajl__tree.c, its head says from where).
# Based on the FreeBSD ports. Changes: Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	yajl
PORTVERSION=	2.1.0
PORTREVISION=	${AZSUPPORT_STAMP:U0}
CATEGORIES=	devel

MAINTAINER=	github@azsupport.com
COMMENT=	Portable JSON parsing and serialization library in ANSI C (of azsupport/ports)
WWW=		http://lloyd.github.com/yajl/

LICENSE=	ISCL

USE_GITHUB=	yes
GH_ACCOUNT=	lloyd

# -O0 of the official port kept, its -g not (07.12.2026, tools/debug-check.sh of the full
# rebuild: lib/libyajl_s.a with debug information; strip of install/strip takes it from the
# programs and the shared library only)
CFLAGS+=	-O0
# PIE (03.12.2026, hardening-check: json_reformat and json_verify EXEC), as net/3proxy:
# Mk/Features/pie.mk gives a cmake port -DCMAKE_POSITION_INDEPENDENT_CODE alone, and CMake
# links a program with -pie only after check_pie_supported() under the policy CMP0083
CFLAGS+=	-fPIE -fPIC
LDFLAGS+=	-pie

USE_LDCONFIG=	yes
USES=		cmake cpe

CPE_VENDOR=	yajl_project

PLIST_SUB=	VERSION=${PORTVERSION}

TEST_TARGET=	test test-api

post-patch:
	@${REINPLACE_CMD} -e "s,share/pkgconfig,libdata/pkgconfig,g" \
		${WRKSRC}/src/CMakeLists.txt
	@${REINPLACE_CMD} -e 's|include/yajl|include|' \
		${WRKSRC}/src/yajl.pc.cmake

# a cmake port: PIE, BIND_NOW and RELRO checked (tools/hardening-check.sh)
post-install:
	@${SH} ${.CURDIR:H:H}/tools/hardening-check.sh ${STAGEDIR}${PREFIX}/lib ${STAGEDIR}${PREFIX}/bin

.include <bsd.port.mk>
