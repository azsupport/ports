# www/node18 of azsupport/ports: Node.js 18.20.8, the last 18.x (end of life since
# 30.04.2025), for a legacy project (aZ, 11.11.2026), back in the ports (the official
# port went on 2025-09-03): the official port of its last state (freebsd-ports
# d0f03d433e19, the parent of its removal f9d9e0a5dd66, the same as 2025Q3) with its
# patches, Makefile.version, distinfo and pkg-descr, made as our www/node24: on the
# shared libraries of azbsd, with the run path /usr/local/azbsd/lib (our ports link each
# other's shared libraries: aZ, 10.11.2026): c-ares, ICU, nghttp2 and libuv of azbsd
# instead of dns/c-ares, devel/icu, www/libnghttp2 and devel/libuv, and brotli of
# archivers/brotli of this tree (aZ, 12.12.2026 20:04: a port of its own) (Node 18 takes
# them newer than it bundles: the official port built with those of the ports, ICU 76 with
# its patch-icu); llhttp of www/llhttp (9.4.3,
# the llhttp the patches of SUSE below put into Node 18: llhttp 9 fills its
# llhttp_settings_t in another order than the llhttp 6.1.1 of 18.20.8, which
# src/node_http_parser.cc of 18.20.8 does not compile with); the OpenSSL of
# security/openssl of this tree (USES=ssl: aZ, 12.12.2026 18:32), with the CA store of the
# base system (its OPENSSLDIR /etc/ssl, as node24: no security/ca_root_nss), and the zlib of
# the base system. Bundled, as Node 18 has no option for a shared one: ada 2.8.0 (no
# --shared-ada; our devel/libada is ada 3), uvwasi 0.0.19 (no --shared-uvwasi; it
# builds on the uv.h of azbsd), HdrHistogram, simdutf and base64; GoogleTest goes into
# the test program cctest only, which is not installed; ngtcp2 and nghttp3 are not
# built (QUIC: Node 18 has it only with the QUIC API of an OpenSSL fork). Node 18
# has no SQLite and no zstd. npm, Yarn and corepack: www/npm-node18,
# www/yarn-node18 and www/corepack-node18 (aZ, 11.11.2026: one of node18 and node24,
# with their npm, yarn and corepack; CONFLICTS_INSTALL). No DTrace (the configure of
# Node.js has it off on FreeBSD; so no objdump of devel/binutils either, a
# BUILD_DEPENDS of the official port for tools/genv8constants.py of DTrace builds
# only), JIT on, no documents (DOCS off). pkg-plist: that of the official port
# without corepack and, as node24, without the headers of the bundled OpenSSL,
# which post-install-BUNDLED_SSL-on adds.
#
# The fixes of the vulnerabilities after the end of life (aZ, 11.11.2026: the
# patches of the distributions that still ship Node 18), as SUSE has them for the
# nodejs18 18.20.8 of SUSE Linux Enterprise 15 SP4 LTSS (Adam Majer, 15.09.2026;
# https://api.opensuse.org/public/source/SUSE:SLE-15-SP4:Update/nodejs18.46615), in
# files/suse: CVE-2026-21637.patch, CVE-2025-59465.patch and cves.patch (without the
# parts the libraries of azbsd and www/llhttp take the place of: its header says
# which), applied in the order of SUSE (EXTRA_PATCHES, before the patches of the
# official port, which touch other files): CVE-2025-23166, CVE-2025-23167 (llhttp
# 9), CVE-2025-55131, CVE-2025-59465, CVE-2025-59466, CVE-2026-21637,
# CVE-2026-21710, CVE-2026-21713, CVE-2026-21714, CVE-2026-21717, CVE-2026-48618,
# CVE-2026-48619, CVE-2026-48928, CVE-2026-48930, CVE-2026-48931, CVE-2026-48932
# and CVE-2026-58044 (one fix), CVE-2026-48933, CVE-2026-48934, CVE-2026-48937,
# CVE-2026-56846, CVE-2026-56848, CVE-2026-56850, CVE-2026-58040, CVE-2026-58042,
# CVE-2026-58045; in undici CVE-2026-6733, CVE-2026-9679, CVE-2026-11525,
# CVE-2026-12151, CVE-2026-15157, CVE-2026-16728, CVE-2026-16729, CVE-2026-22036
# (SUSE backports them into the undici 5.29.0 of 18.20.8, which stays 5.29.0; the
# undici 6.29.1 below takes its place). They are all the fixes of Debian 12 for its
# nodejs 18.20.4 (18.20.4+dfsg-1~deb12u3, 16.08.2026) and more.
#
# Then the fixes no distribution has for Node 18 that touch the legacy project, an
# application of node behind nginx, which does TLS and HTTP/2 and gives node plain
# HTTP/1.1 (aZ, 12.11.2026): of the Node.js 22 security releases of 21.10.2026
# (22.23.4) and 11.11.2026 (22.23.5), in files/upstream, each with its commit of
# nodejs/node and how the backport differs, applied after those of SUSE:
# CVE-2026-105482 (dns: names with a NUL byte), CVE-2026-105481 (http.Agent: a
# response that came before its request on a kept-alive socket), CVE-2026-106069
# and CVE-2026-106072 (tls.checkServerIdentity(): hosts that are IPv4 addresses
# only in a non-canonical form; on tls-ipv6-ip-san.patch, its predecessor: IPv6
# hosts against IP-Address SANs, which the fix of CVE-2026-48618 broke),
# CVE-2026-106074 (the random caches of crypto in user-land startup snapshots),
# CVE-2026-123877 (https.Agent: sockets and TLS sessions shared between TLS
# policies), CVE-2026-123862 (zlib: params() then destroy()); and undici 6.29.1,
# the bundle of Node.js 22.23.4 (nodejs/node 857be5afa358: deps/undici/undici.js,
# the distfile node-v22.23.4-undici.js, put over that of 18.20.8 in post-patch;
# undici-6.29.1.patch gives process.versions its version), in the place of the
# undici 5.29.0 with the backports of SUSE: undici 6 runs on Node 18.17 and later
# (Node.js 20 moved to it within its LTS line), and Node 18 takes fetch(),
# FormData, Headers, Request and Response of it. Then the fixes of the TLS and
# HTTP/2 code of node, those for its servers too (aZ, 12.11.2026: the node of the
# project seems to make no https requests to the outside; patched all the same),
# in files/upstream as well: tls-spki-blocklist.patch (22.23.4, nodejs/node
# 4342503fd8b5, no CVE of Node.js: the eight eMudhra/emSign intermediates whose keys
# were compromised in October 2026, refused as CERT_REVOKED by a verify callback on
# every SSL_CTX of node, with the CA store of the base system as with any other),
# of 22.23.5 CVE-2026-123863, CVE-2026-123864, CVE-2026-123865, CVE-2026-123866,
# CVE-2026-123867, CVE-2026-123872 (three commits) and CVE-2026-123875, and of
# 24.22.3 (fixed there and not in 22.x; Node 18 has their code) CVE-2026-123828,
# CVE-2026-123868 and CVE-2026-123874. Not taken: CVE-2026-126051 (a TLS server
# whose socket is destroyed before its onclienthello and oncertcb callbacks run:
# Node 24 runs them from an immediate; Node 18, as 22, calls them in the
# handshake itself, so no socket is destroyed in between); CVE-2026-123871 (the
# proxy support of http and https, which Node 18 does not have); CVE-2026-106071,
# CVE-2026-106073, CVE-2026-123829 and CVE-2026-123873 (the Permission Model, Node
# 20 and later); CVE-2026-105483 (code of Node 24 and later), CVE-2026-106070
# (zlib.ZipFile of Node 26). The others of 2025 and 2026 are of the Permission
# Model, node:sqlite, Windows or code of Node 20 and later; CVE-2026-111497 is in
# the brotli of 18.20.8, not in the brotli 1.2.1 of archivers/brotli. llhttp 9.4.4 (22.23.5,
# nodejs/node 554fff40f0) fixes the check of header values in its SIMD code of
# arm64 (NEON) and WebAssembly; the C and SSE4.2 code of amd64 parses as 9.4.3
# does, the llhttp of www/llhttp (a differential fuzzing of the two, 12.11.2026).
#
# Of the Node.js security release of 09.12.2026 (22.24.0, 24.24.0; aZ,
# 12.12.2026), in files/upstream as well, applied after those above, each with
# its commit of nodejs/node (22.24.0) and how the backport differs:
# CVE-2026-143937 (PSK servers without a session id context), CVE-2026-143938
# (an SNI context with ca: []), CVE-2026-143941 (HTTP/2 respondWithFD(): use
# after free), CVE-2026-143942 (authorized over a TLS 1.2 renegotiation),
# CVE-2026-143943 (bracketed IPv6 hosts in checkServerIdentity()),
# CVE-2026-144276 (http.request() with an https.Agent and a checkServerIdentity
# of its own), CVE-2026-143948 (no passphrase prompt for a public key in PEM),
# CVE-2026-143947 (external TLS session caches bound to the SNI, here to that
# of the ClientHello, which upstream misses), CVE-2026-144277 (client sessions
# of unverified connections), CVE-2026-143940 (the crl of an SNI context
# without a certificate), CVE-2026-144283 (no dispatch on destroyed sockets:
# HTTP/1, TLS and HTTP/2), CVE-2026-143884 (an HTTP/2 termination by nghttp2
# after a GOAWAY of the session reported, the peer closing the connection seen
# after a GOAWAY; without the graceful close of HTTP/2 sessions of Node 20 and
# later, which 18 does not have, with its hasPendingData()), CVE-2026-143936
# (inbound DATA charged to maxSessionMemory until JavaScript consumes it, which
# completes the fix of CVE-2026-123868 taken above; on the paused receive of
# nghttp2 that 18 keeps, which nodejs/node 4355d35994 took out of 22). Not
# taken: CVE-2026-144275 (the proxy support of http and https, which Node 18
# does not have), CVE-2026-143949 (its record names Node 24 alone).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	node
PORTVERSION=	${NODEJS_PORTVERSION}
PORTREVISION=	${AZBSD_STAMP:U0}
DISTVERSIONPREFIX=	v
CATEGORIES=	www
MASTER_SITES=	https://nodejs.org/dist/v${PORTVERSION}/ \
		https://raw.githubusercontent.com/nodejs/node/v${UNDICI_NODE}/deps/undici/undici.js?dummy=/:undici
PKGNAMESUFFIX=	${PORTVERSION:R:R}
DISTFILES=	${DISTNAME}${EXTRACT_SUFX} \
		node-v${UNDICI_NODE}-undici.js:undici
EXTRACT_ONLY=	${DISTNAME}${EXTRACT_SUFX}

MAINTAINER=	github@azsupport.com
COMMENT=	V8 JavaScript for client and server (of azsupport/ports)
WWW=		https://nodejs.org/ \
		https://github.com/nodejs/node \
		https://github.com/azsupport/ports

LICENSE=	MIT
LICENSE_FILE=	${WRKSRC}/LICENSE

BROKEN_SSL=	libressl libressl-devel
BROKEN_SSL_REASON=	Node.js ${PORTVERSION:R:R}.x requires OpenSSL or the BUNDLED_SSL option enabled
ONLY_FOR_ARCHS=	aarch64 amd64 armv6 armv7 i386 powerpc64 powerpc64le

# the libraries of azbsd that node links, with their run path
AZBSD_NODE_LIBS=	c-ares:libcares.so icu:libicui18n.so nghttp2:libnghttp2.so libuv:libuv.so
BUILD_DEPENDS=	${AZBSD_NODE_LIBS:@l@${AZBSD_PREFIX}/lib/${l:C/^[^:]*://}:azbsd/${l:C/:.*//}@}
LIB_DEPENDS+=	libbrotlidec.so:archivers/brotli \
		libllhttp.so:www/llhttp
RUN_DEPENDS=	${AZBSD_NODE_LIBS:@l@${AZBSD_PREFIX}/lib/${l:C/^[^:]*://}:azbsd/${l:C/:.*//}@} \
		node18-corepack>=0:www/corepack-node18

# python: the configure of Node 18 takes Python 3.6 to 3.13
USES=		compiler:c++11-lib gmake localbase pkgconfig python:3.9-3.13,build \
		shebangfix tar:xz

# the security fixes (see the top): those of SUSE in its order, then those of
# Node.js 22 and 24, made on them in this order (later ones build on earlier ones
# where they touch the same files: src/crypto/crypto_tls.cc,
# src/crypto/crypto_context.cc, src/node_http2.cc, lib/tls.js and
# lib/_tls_wrap.js)
EXTRA_PATCHES=	${FILESDIR}/suse/CVE-2026-21637.patch:-p1 \
		${FILESDIR}/suse/CVE-2025-59465.patch:-p1 \
		${FILESDIR}/suse/cves.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-105482.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-105481.patch:-p1 \
		${FILESDIR}/upstream/tls-ipv6-ip-san.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-106069.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-106074.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-123877.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-123862.patch:-p1 \
		${FILESDIR}/upstream/undici-6.29.1.patch:-p1 \
		${FILESDIR}/upstream/tls-spki-blocklist.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-123875.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-123865.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-123863.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-123864.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-123867.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-123866.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-123872.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-123868.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-123828.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-123874.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-143937.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-143938.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-143941.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-143942.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-143943.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-144276.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-143948.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-143947.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-144277.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-143940.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-144283.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-143884.patch:-p1 \
		${FILESDIR}/upstream/CVE-2026-143936.patch:-p1

# undici: deps/undici/undici.js of this release of Node.js 22 (see the top), a
# distfile of its own; the framework puts the name of the distfile after the site,
# where GitHub takes it for a query (?dummy=/) and fetch(1) names the file by it
UNDICI_NODE=	22.23.4

# llhttp: Node 18 links -lhttp_parser without --shared-http-parser-libname and has
# no pkg-config name for it, so no -L either: the -L${LOCALBASE}/lib of
# USES=localbase is in LIBS, which the makefiles of gyp set for each target
# ("unable to find library -lllhttp": run 43053513194); it comes after the -L of azbsd
# of LDFLAGS on the command line of the linker. llhttp.h comes from
# ${LOCALBASE}/include (USES=localbase).
CONFIGURE_ARGS=	--prefix=${PREFIX:S|^${DESTDIR}||} \
		--shared-brotli \
		--shared-cares \
		--shared-http-parser \
		--shared-http-parser-libname=llhttp \
		--shared-http-parser-libpath=${LOCALBASE}/lib \
		--shared-libuv \
		--shared-nghttp2 \
		--shared-zlib \
		--with-intl=system-icu \
		--without-corepack \
		--without-npm
# The configure of node takes the include directories and the -L of the shared
# libraries from pkg-config: those of azbsd first (c-ares, ICU, nghttp2, libuv), then
# those of the ports of this tree (brotli, the OpenSSL of security/openssl), then zlib of
# the base system. The -L of azbsd goes before the
# -L${LOCALBASE}/lib of USES=localbase, so that a library of the same name in
# ${LOCALBASE}/lib (an official package of the build machine) is not taken instead.
CONFIGURE_ENV=	PKG_CONFIG_LIBDIR=${AZBSD_PREFIX}/lib/pkgconfig:${LOCALBASE}/libdata/pkgconfig:/usr/libdata/pkgconfig
LDFLAGS+=	-L${AZBSD_PREFIX}/lib -Wl,-rpath,${AZBSD_PREFIX}/lib
HAS_CONFIGURE=	yes
MAKE_ENV=	CC.host="${CCACHE_BIN} ${CC}" \
		CFLAGS.host="${CFLAGS}" \
		CXX.host="${CCACHE_BIN} ${CXX}" \
		CXXFLAGS.host="${CXXFLAGS}" \
		LDFLAGS.host="${LDFLAGS}" \
		LINK.host="${CXX}"
REINPLACE_ARGS=	-i ''

CONFLICTS_INSTALL=	node[0-9][0-9]

SHEBANG_FILES=	deps/v8/third_party/inspector_protocol/*.py \
		deps/v8/tools/*.py \
		tools/*.py \
		tools/inspector_protocol/*.py

OPTIONS_DEFINE=	BUNDLED_SSL DOCS JIT
OPTIONS_DEFAULT=JIT
OPTIONS_SUB=	yes
BUNDLED_SSL_DESC=	Use bundled OpenSSL implementation from node.js
JIT_DESC=		Use Just In Time compiler

BUNDLED_SSL_CONFIGURE_OFF=	--openssl-use-def-ca-store --shared-openssl
BUNDLED_SSL_USES_OFF=	ssl
JIT_CONFIGURE_OFF=	--v8-lite-mode

.include "Makefile.version"
.include <bsd.port.pre.mk>

.if ${COMPILER_TYPE} == clang && (${ARCH} == aarch64 || ${ARCH} == armv7 || ${ARCH:Mpowerpc64*})
CXXFLAGS+=	-Wno-error=enum-constexpr-conversion
.endif

.if ${PORT_OPTIONS:MBUNDLED_SSL} && ${ARCH} != amd64
CONFIGURE_ARGS+=--openssl-no-asm
.endif

post-patch:
	@${REINPLACE_CMD} -e 's|/usr/local|${LOCALBASE}|' ${WRKSRC}/tools/v8_gypfiles/v8.gyp
# Clean up bundled libraries (those above; not the ones Node 18 has no option for)
	@${RM} -r ${WRKSRC}/deps/brotli/
	@${RM} -r ${WRKSRC}/deps/cares/
	@${RM} -r ${WRKSRC}/deps/corepack/
	@${RM} -r ${WRKSRC}/deps/icu-small/
	@${RM} -r ${WRKSRC}/deps/llhttp/
	@${RM} -r ${WRKSRC}/deps/nghttp2/
	@${RM} -r ${WRKSRC}/deps/npm/
	@${RM} -r ${WRKSRC}/deps/uv/
	@${RM} -r ${WRKSRC}/deps/zlib/
# undici 6.29.1 (see the top) in the place of the bundle of 18.20.8, which node
# builds in as internal/deps/undici/undici (deps/undici/src is not built)
	${CP} ${DISTDIR}/node-v${UNDICI_NODE}-undici.js ${WRKSRC}/deps/undici/undici.js

post-configure:
	# Post-process Makefile and *.mk files created by node-gyp and remove
	# all occurrences of -I${LOCALBASE}/include. C*FLAGS include this
	# before all -I../deps/* for bundled code. This can cause build
	# breakages if the dependency is installed in ${LOCALBASE}. The
	# USES+=localbase # above will ensure that we pick up includes for real
	# external dependencies.
	@${FIND} ${WRKSRC}/out -type f -print0 | ${XARGS} -0 ${REINPLACE_CMD} -e "s|-I${LOCALBASE}/include||g"
# the include directory of azbsd, as pkg-config gave it
	@${GREP} -q -- '${AZBSD_PREFIX}/include' ${WRKSRC}/config.gypi || \
		{ ${ECHO_MSG} "config.gypi: no include directory ${AZBSD_PREFIX}/include (pkg-config of azbsd)"; ${FALSE}; }

# The recipe of the target install of the Makefile of Node 18 without its
# prerequisite all: all runs make -C out again, and in run 45702768445 that make
# compiled the objects of V8 a second time, one at a time (do-install has no -j):
# 368 of the 811 of v8_base_without_compiler in an hour, with the same commands as
# the build. The build has made all already; Node 24 does not rebuild.
do-install:
	cd ${WRKSRC} && ${SETENV} ${MAKE_ENV} ${PYTHON_CMD} tools/install.py install '${STAGEDIR}' '${PREFIX}'

post-install:
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/bin/node
# bin/node: the libraries of azbsd by its run path, llhttp of www/llhttp, brotli and the
# OpenSSL of the ports of this tree, the zlib of the base system
	@${READELF} -d ${STAGEDIR}${PREFIX}/bin/node | ${GREP} -E -q '(RUNPATH|RPATH).*${AZBSD_PREFIX}/lib' || \
		{ ${ECHO_MSG} "bin/node has no run path ${AZBSD_PREFIX}/lib"; ${FALSE}; }
.for l in libbrotlidec libcares libicui18n libnghttp2 libuv libllhttp libssl libcrypto libz
	@${READELF} -d ${STAGEDIR}${PREFIX}/bin/node | ${GREP} -q 'Shared library: \[${l}\.so' || \
		{ ${ECHO_MSG} "bin/node does not link ${l}"; ${FALSE}; }
.endfor

post-install-BUNDLED_SSL-on:
	cd ${STAGEDIR}${PREFIX} && ${FIND} include/node/openssl/ -type f >> ${TMPPLIST}

.include <bsd.port.post.mk>
