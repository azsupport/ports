# databases/hiredis of azsupport/ports: hiredis, the C client library of Redis, as a port of this tree
# (aZ, 14.12.2026 05:38: the libraries that packages of this tree had compiled in, a port each, «все,
# вначале самые нужные»; hiredis the first), in the place of the official databases/hiredis, which is
# at the commit 7ab6b82 of 15.03.2024 (1.2.0 and 15 commits; its DISTVERSION 1.3.0-15 says another
# version) and has none of the fixes of 2026: hiredis 1.5.1 (19.11.2026), the tag v1.5.1 of
# https://github.com/redis/hiredis (644e399), with
# - the depth of nested replies capped at 1024 (the maxdepth of redisReader, 724bb0f and 932f3a5:
#   a reply nested deeper overflowed the stack of the client) and the count of the elements of a
#   map of RESP3 checked before it is doubled (af083b4): what a server, or whatever stands between,
#   can send;
# - TLS: the name of the peer verified when asked (verify_name, bdee0ce), the queued errors of a
#   TCP connect read (3d2a935, 221c1b7, bd812ea);
# - the doubles of RESP3 parsed by ffc (a C port of fast_float, its MIT option; ffc.h).
# The changes against the official port:
# - the shared libraries alone (BUILD_SHARED_LIBS, the default of its CMakeLists.txt): no
#   libhiredis.a and libhiredis_ssl.a, which the official port builds by its patch of
#   CMakeLists.txt (the ports of this tree link the libraries of the ports dynamically, aZ
#   13.12.2026 11:37: «у нас теперь правило - динамически линкуем порты»); their SONAME that
#   of CMakeLists.txt, libhiredis.so.1 and libhiredis_ssl.so.1 (the official port has
#   libhiredis.so.1.2.1, by its patch of hiredis.h);
# - SSL an option, on as the official port has it always: libhiredis_ssl on the OpenSSL of
#   security/openssl of this tree (DEFAULT_VERSIONS ssl=openssl), named to the FindOpenSSL of
#   CMake by OPENSSL_ROOT_DIR, its NEEDED checked in post-stage;
# - no file of NuGet (ENABLE_NUGET, as the official port), the tests not built (they need a
#   redis-server);
# - the revision of the build (AZBSD_STAMP), and the flags and protections of the ports of
#   this tree; the libraries stripped by the install/strip of CMake (Mk/Uses/cmake.mk), checked
#   in post-stage.
# No port of this tree links it: the hiredis of swoole 4.8 and openswoole 4.12 calls the
# coroutine sockets of swoole (their thirdparty/hiredis with swoole_socket_hook.h), and that of
# Redis 8.2 has its sds renamed (hi_sds*, against the sds of Redis in redis-server); why they
# stay compiled in: ports/research/261214-hiredis.md of azsupport/azsupport.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	hiredis
DISTVERSIONPREFIX=	v
DISTVERSION=	1.5.1
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	databases

MAINTAINER=	github@azsupport.com
COMMENT=	Minimalistic C client library for the Redis database (of azsupport/ports)
WWW=		https://github.com/redis/hiredis \
		https://github.com/azsupport/ports

# the parser of doubles of ffc.h is under the MIT licence (its notice there)
LICENSE=	BSD3CLAUSE MIT
LICENSE_COMB=	multi
LICENSE_FILE_BSD3CLAUSE=	${WRKSRC}/COPYING

USES=		cmake cpe
CPE_VENDOR=	redis
USE_GITHUB=	yes
GH_ACCOUNT=	redis
USE_LDCONFIG=	yes

CMAKE_ON=	DISABLE_TESTS
CMAKE_OFF=	ENABLE_EXAMPLES ENABLE_NUGET

PLIST_SUB=	DISTVERSION=${DISTVERSION}

OPTIONS_DEFINE=		SSL
OPTIONS_DEFAULT=	SSL
OPTIONS_SUB=		yes
SSL_DESC=		TLS connections: libhiredis_ssl, on the OpenSSL of security/openssl
SSL_USES=		ssl
SSL_CMAKE_BOOL=		ENABLE_SSL
SSL_CMAKE_ON=		-DOPENSSL_ROOT_DIR=${OPENSSLBASE}

.include <bsd.port.options.mk>

# the libraries: stripped (no .symtab), their SONAME; libhiredis_ssl on libssl and libcrypto of
# security/openssl alone (the base system has another libssl.so and openssl.pc)
post-stage:
	@for l in hiredis ${PORT_OPTIONS:MSSL:S/SSL/hiredis_ssl/}; do \
		f="${STAGEDIR}${PREFIX}/lib/lib$$l.so.${DISTVERSION}"; \
		[ -f "$$f" ] && [ ! -L "$$f" ] || { ${ECHO_MSG} "===>  no lib/lib$$l.so.${DISTVERSION}"; exit 1; }; \
		s="$$(/usr/bin/readelf -d "$$f" | ${SED} -n -E 's/.*SONAME.*\[(.*)\].*/\1/p')"; \
		[ "$$s" = "lib$$l.so.1" ] || { ${ECHO_MSG} "===>  lib$$l.so.${DISTVERSION}: the SONAME $${s:-none}, not lib$$l.so.1"; exit 1; }; \
		! /usr/bin/readelf -S "$$f" | ${GREP} -q -E '[.](symtab|debug_info)( |$$)' || \
			{ ${ECHO_MSG} "===>  lib$$l.so.${DISTVERSION} is not stripped"; exit 1; }; \
	done
.if ${PORT_OPTIONS:MSSL}
	@n="$$(/usr/bin/readelf -d ${STAGEDIR}${PREFIX}/lib/libhiredis_ssl.so.${DISTVERSION} | \
		${SED} -n -E 's/.*NEEDED.*\[(lib(ssl|crypto)\.so\.[0-9]+)\].*/\1/p' | ${SORT} | ${TR} '\n' ' ')"; \
	[ "$$n" = "libcrypto.so.${OPENSSL_SHLIBVER} libssl.so.${OPENSSL_SHLIBVER} " ] || \
		{ ${ECHO_MSG} "===>  libhiredis_ssl links $${n:-no libssl and libcrypto}, not libcrypto.so.${OPENSSL_SHLIBVER} and libssl.so.${OPENSSL_SHLIBVER} of security/openssl"; exit 1; }
.endif

.include <bsd.port.mk>
