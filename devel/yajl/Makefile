# devel/yajl of azsupport/ports in the place of the official one (its Makefile of the
# pinned commit of tools/build.sh, distinfo, pkg-descr, pkg-plist and files/patch-cmake4):
# YAJL 2.1.0, the JSON parser security/modsecurity3 reads request bodies with (aZ,
# 03.12.2026: ModSecurity for www/nginx), with the fix of CVE-2023-33460 that the
# official port has not (files/patch-src_yajl__tree.c, its head says from where).
# Compiled by GCC 16 (USES=azgcc), the rule of the choice of the compiler (a C library that
# gcc16 makes clearly faster: docs/compiler-choice/decision.md of azsupport/azsupport, aZ
# 27.11.2026 08:43; for the ports that came after that measurement, aZ 08.12.2026 11:06):
# lib-bench3 (the callbacks of ModSecurity on 8 MB of JSON in chunks of 64 KB, yajl_tree_parse,
# yajl_gen, json_reformat) faster with gcc16 than with clang 23 by 8.0 % (AMD EPYC 9V45,
# lib-bench.yml 48043390030), 8.3 % (Intel Xeon 6975P-C, 48046122546) and 10.5 % (AMD EPYC 7763,
# 48046127035), ahead in 7 of 7 rounds in each. Its CMakeLists gives GCC -fvisibility=hidden, as
# it did in the measurement.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	yajl
PORTVERSION=	2.1.0
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	devel

MAINTAINER=	github@azsupport.com
COMMENT=	Portable JSON parsing and serialization library in ANSI C (of azsupport/ports)
WWW=		http://lloyd.github.com/yajl/

LICENSE=	ISCL

USE_GITHUB=	yes
GH_ACCOUNT=	lloyd

# no CFLAGS+= -g -O0 of the official port (added by its commit 4d3b3b848c of 10.07.2014
# with a pkg-config fix, its message says no reason): its -g put debug information into
# lib/libyajl_s.a (07.12.2026, tools/debug-check.sh of the full rebuild; strip of
# install/strip takes it from the programs and the shared library only), and its -O0 did
# nothing (08.12.2026).
# The -O of CFLAGS (tools/make.conf.in: -O3): the CMakeLists.txt of yajl sets its own
# CMAKE_C_FLAGS_RELEASE, -DNDEBUG -O2 -Wuninitialized, over the one of Mk/Uses/cmake.mk
# (CFLAGS -DNDEBUG), and it comes after CMAKE_C_FLAGS on the line of the compiler: the
# package was -O2. post-patch takes its -O2 out, post-configure stops the build when
# build.ninja still has an -O other than the one of CFLAGS (aZ 08.12.2026 09:51: «ну ты
# поправил на -o3?»).
# PIE (03.12.2026, hardening-check: json_reformat and json_verify EXEC), as net/3proxy:
# Mk/Features/pie.mk gives a cmake port -DCMAKE_POSITION_INDEPENDENT_CODE alone, and CMake
# links a program with -pie only after check_pie_supported() under the policy CMP0083
CFLAGS+=	-fPIE -fPIC
LDFLAGS+=	-pie

USE_LDCONFIG=	yes
USES=		azgcc cmake cpe

CPE_VENDOR=	yajl_project

PLIST_SUB=	VERSION=${PORTVERSION}

TEST_TARGET=	test test-api

post-patch:
	@${REINPLACE_CMD} -e "s,share/pkgconfig,libdata/pkgconfig,g" \
		${WRKSRC}/src/CMakeLists.txt
	@${REINPLACE_CMD} -e 's|include/yajl|include|' \
		${WRKSRC}/src/yajl.pc.cmake
	@${REINPLACE_CMD} -e '/CMAKE_C_FLAGS_RELEASE/s/ -O2//' \
		${WRKSRC}/CMakeLists.txt

post-configure:
	@cd ${CONFIGURE_WRKSRC} && [ -f build.ninja ] && \
		if ${GREP} -n -E -e '(^| )-O([0-2sgz]|fast)( |$$)' build.ninja; then \
			${ECHO_MSG} "===>  yajl: an -O of its own in build.ninja, not the one of CFLAGS"; \
			${FALSE}; \
		fi

# a cmake port: PIE, BIND_NOW and RELRO checked (tools/hardening-check.sh)
post-install:
	@${SH} ${.CURDIR:H:H}/tools/hardening-check.sh ${STAGEDIR}${PREFIX}/lib ${STAGEDIR}${PREFIX}/bin

.include <bsd.port.mk>
