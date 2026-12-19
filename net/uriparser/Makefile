# net/uriparser of azsupport/ports: uriparser, the RFC 3986 URI library, as a port of this tree,
# for ext/uri of PHP 8.5 (lang/php85: --with-external-uriparser), which compiled in its own copy
# until 19.12.2026 (ext/uri/uriparser of php-src, the same uriparser 1.0.3) (aZ, 19.12.2026
# 06:30: «а у нас все вшитые библиотеки в пхп что мы используем залинкованы на внешние в
# целях новизны и защиты от уязвимостей?»): one library that a new release of uriparser
# updates without a new PHP. uriparser 1.0.3 (31.10.2026), the last release of
# https://github.com/uriparser/uriparser (the tag uriparser-1.0.3; its release tarball, the
# SHA-256 of the official distinfo); the official net/uriparser of freebsd-ports main
# a88ed001 (19.12.2026, the same as at the pinned f8c5246e), with these changes:
# - its patch of src/UriMemory.c made again on 1.0.3 (the official one has an offset of 7
#   lines there): __BSD_VISIBLE for reallocarray(3), which the stdlib.h of FreeBSD 15.1
#   declares for the BSD alone, and the POSIX 2024 of UriMemory.c hides; upstream master
#   (f52d237, 06.12.2026) has not changed it;
# - no option DOCS and no distfiles of the documentation (-doc.zip, -doc.qch: the official
#   port fetches them even with DOCS off), no googletest (the tests not built), the licence
#   that of what the package has (the library and bin/uriparse: BSD-3-Clause; the official
#   names the LGPL of the tests and the Apache licence of the fuzzers too);
# - the revision of the build (AZBSD_STAMP), and the flags and protections of the ports of
#   this tree; the library and bin/uriparse stripped by the install/strip of CMake
#   (Mk/Uses/cmake.mk), the SONAME and the strip checked in post-stage.
# Compiled by GCC 16 (USES=azgcc), the rule of the choice of the compiler (a C library that
# gcc16 makes clearly faster: docs/compiler-choice/decision.md of azsupport/azsupport, aZ
# 27.11.2026 08:43; for the ports that came after that measurement, aZ 08.12.2026 11:06):
# prog-bench.yml, the group uriparser (tools/prog-bench/uriparser.c: what ext/uri of PHP 8.5
# asks of it), 9 rounds each, gcc16 against clang 23 - the parse of 16 URIs -41.7 % (AMD EPYC
# 9V74, 50484096996), -47.3 % (AMD EPYC 7763, 50484871597), -31.4 % (Intel Xeon 6975P-C,
# 50484887192); the normalization of each -20.9, -22.8, -19.4 %; the resolution of RFC 3986 5.4
# -16.6, -21.0, -12.4 %: ahead in 9 of 9 rounds, the ranges apart, on each CPU. Slower on
# uriEscapeA (+3.9 to +11.1 %) and on uriDissectQueryMallocA (-0.0 to +5.6 %), which ext/uri
# does not call. Its CMakeLists gives GCC -fvisibility=hidden, as it did in the measurement.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	uriparser
DISTVERSION=	1.0.3
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	net
MASTER_SITES=	https://github.com/${PORTNAME}/${PORTNAME}/releases/download/${PORTNAME}-${DISTVERSION}/

MAINTAINER=	github@azsupport.com
COMMENT=	URI parsing library (of azsupport/ports)
WWW=		https://github.com/uriparser/uriparser \
		https://github.com/azsupport/ports

LICENSE=	BSD3CLAUSE
LICENSE_FILE=	${WRKSRC}/COPYING.BSD-3-Clause

USES=		azgcc cmake cpe pathfix tar:xz
CPE_VENDOR=	uriparser_project
USE_LDCONFIG=	yes

CMAKE_OFF=	URIPARSER_BUILD_DOCS URIPARSER_BUILD_TESTS

PLIST_SUB=	DISTVERSION=${DISTVERSION}

# the library and the tool: stripped (no .symtab), the SONAME of the library liburiparser.so.1
post-stage:
	@f="${STAGEDIR}${PREFIX}/lib/liburiparser.so.1.2.3"; \
	[ -f "$$f" ] && [ ! -L "$$f" ] || { ${ECHO_MSG} "===>  no lib/liburiparser.so.1.2.3"; exit 1; }; \
	s="$$(/usr/bin/readelf -d "$$f" | ${SED} -n -E 's/.*SONAME.*\[(.*)\].*/\1/p')"; \
	[ "$$s" = "liburiparser.so.1" ] || { ${ECHO_MSG} "===>  liburiparser.so.1.2.3: the SONAME $${s:-none}, not liburiparser.so.1"; exit 1; }; \
	for e in "$$f" ${STAGEDIR}${PREFIX}/bin/uriparse; do \
		! /usr/bin/readelf -S "$$e" | ${GREP} -q -E '[.](symtab|debug_info)( |$$)' || \
			{ ${ECHO_MSG} "===>  $${e#${STAGEDIR}} is not stripped"; exit 1; }; \
	done

.include <bsd.port.mk>
