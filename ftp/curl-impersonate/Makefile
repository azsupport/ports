# ftp/curl-impersonate: the curl-impersonate of azsupport/ports in the place of the
# official ftp/curl-impersonate (aZ, 16.11.2026: built from source, the program and
# the library): curl-impersonate 2.4.2 of lexiforest of 07.12.2026, ahead of the official
# port (2.3.2 at the pinned commit and in its main of 08.12.2026; aZ, 30.11.2026 00:35:
# the fingerprints of yt-dlp, 2.3.3 with the order of the cookies as the browsers send them
# and the case of the headers of the recent targets; aZ, 08.12.2026 17:28: its new
# releases), the layout and the patches of CMakeLists.txt, patches/boringssl.patch and
# patches/curl.patch of the official port brought to 2.4.2. 2.4.0 to 2.4.2 change
# patches/curl.patch alone (BoringSSL, curl, nghttp2, nghttp3, ngtcp2, CMakeLists.txt and
# the other patches of upstream are those of 2.3.3): the targets chrome154 (the profile of
# macOS 26.0, with HTTP/3) and firefox160; GREASE in the signature_algorithms of the TLS
# ClientHello over TCP (BoringSSL's SSL_CTX_set_grease_sigalgs_enabled; the option
# CURLOPT_TLS_GREASE_SIGALGS, 1042, and --tls-grease-sigalgs) for chrome152,
# chrome152_macos and chrome154; the trust anchor IDs sorted for chrome154 and shuffled for
# each connection for chrome152 and chrome152_macos, as before (tls_trust_anchors_permute);
# the QUIC version_information of the h3 string (17:, the HTTP/3 targets chrome145 to
# chrome154 and firefox147) given to ngtcp2 as its chosen and available versions, with its
# version negotiation callback (before, only the bytes on the wire had them); no fix of a
# CVE: the fixes below stay. With:
# - the libraries of azbsd and of the ports of this tree where they keep the impersonation
#   and the build (our ports link each other's shared libraries, aZ 10.11.2026): c-ares
#   1.34.9 (the resolver, and the HTTPS records of ECH), libidn2 2.3.8 (IDN; it loads the
#   libiconv of azbsd) and libpsl 0.23.3 (PSL: no list built in, that of
#   dns/public_suffix_list at run time, aZ 19.12.2026), which upstream
#   leaves out on FreeBSD (aZ, 16.11.2026 17:47: IDN and PSL from azbsd, as in ftp/curl
#   and ftp/wget), of the library ports dns/c-ares, dns/libidn2 and dns/libpsl (until
#   14.12.2026 azbsd/<name> with the run path /usr/local/azbsd/lib); brotli 1.2.1 and
#   zstd 1.6.0, the versions upstream pins (its patch of brotli is for IA-64 and LoongArch
#   only), of archivers/brotli and archivers/zstd (since 12.12.2026, ports of their own: aZ
#   20:04), by the hints of ldconfig; zlib of the base system (1.3.2 in 15.1; upstream
#   pins 1.4); their headers alone in a directory of the work. Upstream and the official
#   port build c-ares, brotli, zstd and zlib static into the library and the program;
# - built in, static, into libcurl-impersonate.so alone, their symbols hidden there
#   (--exclude-libs: a process that loads the nghttp2 of azbsd as well keeps the two
#   apart; upstream exports them): BoringSSL 156c7b75 with the patch of upstream (the
#   TLS handshake of the browsers, which the OpenSSL of the base system cannot make),
#   nghttp2 1.63.0 (upstream pins 1.64 or lower: 1.65 dropped the priorities of RFC
#   7540 that the HTTP/2 of the browsers sends; azbsd has 1.71.0), nghttp3 1.15.0 and
#   ngtcp2 1.20.0 with the patches of upstream (the HTTP/3 SETTINGS and the QUIC
#   transport parameters of the browsers; ngtcp2 with its crypto on that BoringSSL:
#   www/libnghttp3 and net/libngtcp2 of this tree have neither), curl 8.23.0 with the
#   patch of upstream (the impersonation itself);
# - the fixes these lack (files/bundled-*.patch): nghttp2 CVE-2026-27135 (upstream
#   943b64c and 5c7df8f of 1.68.1, as RHEL 10 and Debian 13 carry them), ngtcp2
#   CVE-2026-40170 (upstream 708a764 of 1.22.1: qlog, which curl writes with QLOGDIR),
#   in curl the conncache fix of ftp/curl (upstream ef6b17c, after 8.23.0), and
#   CVE-2026-144579 (the SSRF protection of the redirects in the safe mode let
#   0.0.0.0 and the IPv4 addresses inside IPv6 through; ftp/py-curl-cffi 0.17.0 links
#   this library): the fix of upstream after 2.4.2 (786b792 of 13.12.2026: 0.0.0.0
#   and ::ffff:0:0/96, the address of the socket rather than its text; EXTRA_PATCHES
#   below) with ours on top (bundled-curl-ssrf.patch, ours since 04.12.2026: 0.0.0.0/8,
#   ::/96 and 64:ff9b::/96 too); the fixes of curl 8.24.0 for the 7 of its advisories that
#   touch this curl 8.23.0 (upstream 2.4.2 and its main, 2c7e888 on 12.12.2026, are on
#   8.23.0): CVE-2026-111480, 111481, 111950, 111951, 111954, 125700 and 125701
#   (bundled-curl-cve-2026-<number>.patch, those of upstream curl; the fix of 111950
#   brought to the session key of 8.23.0 and that of 125700 to the context of the patch
#   of curl-impersonate, as their heads say; aZ, 12.12.2026: the fixes, the version
#   stays). Not 111482 and 124334 (no libssh2 here), 111878 and
#   111952 (OpenSSL 3 providers: none in BoringSSL), 124333 (no TLS early data with
#   BoringSSL: HAVE_OPENSSL_EARLYDATA of lib/vtls/openssl.h), nor those of GnuTLS,
#   SecTrust, wolfSSL and Schannel. The end of the ALPN selection without the HTTPS record
#   (curl 228bd15, curl-impersonate e600127) and an empty value in the h3 settings string
#   taken as a QUIC transport parameter of length zero (ec2a2317f14f), which this port
#   carried on 2.3.2, are in the patches/curl.patch of upstream since 2.3.3;
# - the program on the shared library (upstream links the static one into it as well):
#   one copy of the code; no static libraries (the official port installs
#   lib/libcurl-impersonate.a and lib/curl-impersonate/*.a): ftp/py-curl-cffi links
#   the shared one;
# - our CFLAGS (-O3, the -march of the level) and LDFLAGS given to every build inside
#   (upstream gives the CFLAGS to BoringSSL and curl only), checked after the build;
#   the jobs of the framework (SUBJOBS);
# - the CA certificates of the base system (/etc/ssl/certs), as ftp/curl (the official
#   port takes what the build machine has);
# - curl-impersonate/2.4.2 in the version of curl (curl_version(), -V), not "local"
#   (no git in the build);
# - the program and the library stripped.
# The rest is upstream's build for FreeBSD: HTTP/2, HTTP/3 and HTTP/3 proxies, ECH with
# the HTTPS records, brotli, zstd, zlib, WebSockets, the export of SSL sessions, IPv6;
# no SCP and SFTP, LDAP, RTMP, GSS-API. The wrappers curl_<browser> are POSIX sh
# (#!/bin/sh): no bash. The layout of the official port (include/curl-impersonate,
# lib/libcurl-impersonate.so, bin/curl-impersonate-config,
# libdata/pkgconfig/libcurl-impersonate.pc), so that ftp/py-curl-cffi, the official port
# as it is (ours: Mk/azbsd-official.mk), builds on it.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	curl-impersonate
DISTVERSIONPREFIX=	v
DISTVERSION=	2.4.2
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	ftp
MASTER_SITES=	https://github.com/google/boringssl/archive/:boringssl \
		https://github.com/curl/curl/archive/:curl \
		https://github.com/nghttp2/nghttp2/releases/download/v1.63.0/:nghttp2 \
		https://github.com/ngtcp2/ngtcp2/releases/download/v1.20.0/:ngtcp2 \
		https://github.com/ngtcp2/nghttp3/releases/download/v1.15.0/:nghttp3
DISTFILES=	${BORING_SSL_COMMIT}.zip:boringssl \
		curl-8_23_0.tar.gz:curl \
		nghttp2-1.63.0.tar.bz2:nghttp2 \
		ngtcp2-1.20.0.tar.bz2:ngtcp2 \
		nghttp3-1.15.0.tar.bz2:nghttp3
DIST_SUBDIR=	${PORTNAME}
EXTRACT_ONLY=	${DISTNAME}${EXTRACT_SUFX}

MAINTAINER=	github@azsupport.com
COMMENT=	Curl with impersonation (of azsupport/ports)
WWW=		https://curl-impersonate.readthedocs.io/en/latest/ \
		https://github.com/lexiforest/curl-impersonate \
		https://github.com/azsupport/ports

LICENSE=	MIT
LICENSE_FILE=	${WRKSRC}/LICENSE

BROKEN_i386=	compilation fails: x86 assembly requires SSE2

# c-ares, libidn2 and libpsl of azbsd (their library ports), brotli and zstd of archivers/ of
# this tree
LIB_DEPENDS+=	libbrotlidec.so:archivers/brotli \
		libcares.so:dns/c-ares \
		libidn2.so:dns/libidn2 \
		libpsl.so:dns/libpsl \
		libzstd.so:archivers/zstd

# no localbase (no -I and -L of /usr/local: the libraries of /usr/local/lib are linked by
# their paths, their headers alone in a directory of the work) and no ssl (the TLS library
# is the BoringSSL inside; nothing of OpenSSL is linked)
USES=		cmake pkgconfig
USE_GITHUB=	yes
GH_ACCOUNT=	lexiforest

BORING_SSL_COMMIT=	156c7b75ae9b8c3b3f847acf264f17594c3859fb

# the fix of upstream after 2.4.2 for CVE-2026-144579 (786b792 of 13.12.2026), a change of
# patches/curl.patch, applied before files/patch-patches_curl.patch; ours goes on top of
# it in post-patch (bundled-curl-ssrf.patch)
EXTRA_PATCHES=	${FILESDIR}/upstream-786b792-location-safe.patch:-p1

# AZBSD_INCLUDE_DIR, AZBSD_LIB_DIR and BASE_ZLIB_LIBRARY: files/patch-CMakeLists.txt
CMAKE_ARGS=	-DAZ_INCLUDE_DIR:PATH=${WRKDIR}/azbsd-include \
		-DAZ_LIB_DIR:PATH=${LOCALBASE}/lib \
		-DBASE_ZLIB_LIBRARY:FILEPATH=/usr/lib/libz.so \
		-DPORTS_LIB_DIR:PATH=${LOCALBASE}/lib \
		-DCURL_CA_BUNDLE:STRING=none \
		-DCURL_CA_PATH:STRING=/etc/ssl/certs \
		-DCURL_IMPERSONATE_VERSION:STRING=${DISTVERSION} \
		-DSUBJOBS:STRING=${MAKE_JOBS_NUMBER}
# PIE (26.11.2026, readelf: curl-impersonate EXEC): Mk/Features/pie.mk gives a cmake
# port -DCMAKE_POSITION_INDEPENDENT_CODE alone, and CMake links a program with -pie only
# after check_pie_supported() under the policy CMP0083 (cmLocalGenerator.cxx); so the
# flags pie.mk gives the other ports, in the flags of every check of cmake (try_compile)
# too: -fPIE -fPIC and -pie (the driver leaves -pie out with -shared); checked by
# tools/hardening-check.sh after the install
CFLAGS+=	-fPIE -fPIC
CXXFLAGS+=	-fPIE -fPIC
LDFLAGS+=	-pie

USE_LDCONFIG=	yes

post-patch:
	@${RLN} ${DISTDIR}/${DIST_SUBDIR}/${BORING_SSL_COMMIT}.zip ${WRKSRC}/${BORING_SSL_COMMIT}.zip
	@${RLN} ${DISTDIR}/${DIST_SUBDIR}/curl-8_23_0.tar.gz ${WRKSRC}/curl-8_23_0.tar.gz
	@${RLN} ${DISTDIR}/${DIST_SUBDIR}/nghttp2-1.63.0.tar.bz2 ${WRKSRC}/nghttp2-1.63.0.tar.bz2
	@${RLN} ${DISTDIR}/${DIST_SUBDIR}/ngtcp2-1.20.0.tar.bz2 ${WRKSRC}/ngtcp2-1.20.0.tar.bz2
	@${RLN} ${DISTDIR}/${DIST_SUBDIR}/nghttp3-1.15.0.tar.bz2 ${WRKSRC}/nghttp3-1.15.0.tar.bz2
	# the fixes of the builds inside (files/bundled-*.patch): their patches in patches/
	${CP} ${FILESDIR}/bundled-nghttp2.patch ${WRKSRC}/patches/nghttp2.patch
	${CAT} ${FILESDIR}/bundled-ngtcp2.patch >> ${WRKSRC}/patches/ngtcp2.patch
	${CAT} ${FILESDIR}/bundled-curl.patch >> ${WRKSRC}/patches/curl.patch
	${CAT} ${FILESDIR}/bundled-curl-ssrf.patch >> ${WRKSRC}/patches/curl.patch
	${CAT} ${FILESDIR}/bundled-curl-cve-2026-111480.patch \
		${FILESDIR}/bundled-curl-cve-2026-111481.patch \
		${FILESDIR}/bundled-curl-cve-2026-111950.patch \
		${FILESDIR}/bundled-curl-cve-2026-111951.patch \
		${FILESDIR}/bundled-curl-cve-2026-111954.patch \
		${FILESDIR}/bundled-curl-cve-2026-125700.patch \
		${FILESDIR}/bundled-curl-cve-2026-125701.patch >> ${WRKSRC}/patches/curl.patch

# the headers of c-ares, libidn2 and libpsl of azbsd, of brotli and zstd of archivers/ and of
# zlib of the base system alone in a directory of the work: no other header of
# /usr/local/include or of /usr/include (an OpenSSL) comes before those of BoringSSL
pre-configure:
	@${REINPLACE_CMD} \
		-e 's|https://github.com/google/boringssl/archive/$${BORINGSSL_COMMIT}.zip|file://$${CMAKE_SOURCE_DIR}/$${BORINGSSL_COMMIT}.zip|' \
		-e 's|https://github.com/nghttp2/nghttp2/releases/download/v$${NGHTTP2_VERSION}/nghttp2-$${NGHTTP2_VERSION}.tar.bz2|file://$${CMAKE_SOURCE_DIR}/nghttp2-$${NGHTTP2_VERSION}.tar.bz2|' \
		-e 's|https://github.com/ngtcp2/ngtcp2/releases/download/v$${NGTCP2_VERSION}/ngtcp2-$${NGTCP2_VERSION}.tar.bz2|file://$${CMAKE_SOURCE_DIR}/ngtcp2-$${NGTCP2_VERSION}.tar.bz2|' \
		-e 's|https://github.com/ngtcp2/nghttp3/releases/download/v$${NGHTTP3_VERSION}/nghttp3-$${NGHTTP3_VERSION}.tar.bz2|file://$${CMAKE_SOURCE_DIR}/nghttp3-$${NGHTTP3_VERSION}.tar.bz2|' \
		-e 's|https://github.com/curl/curl/archive/$${CURL_VERSION}.tar.gz|file://$${CMAKE_SOURCE_DIR}/$${CURL_VERSION}.tar.gz|' \
		${WRKSRC}/CMakeLists.txt
	@${MKDIR} ${WRKDIR}/azbsd-include
	${LN} -sf ${LOCALBASE}/include/ares*.h ${LOCALBASE}/include/brotli \
		${LOCALBASE}/include/idn2.h ${LOCALBASE}/include/libpsl.h \
		${LOCALBASE}/include/zstd.h ${LOCALBASE}/include/zstd_errors.h \
		/usr/include/zlib.h /usr/include/zconf.h ${WRKDIR}/azbsd-include/

# our CFLAGS in every build inside (the cache of each), shown in the log
post-build:
.for d in boringssl nghttp2 nghttp3 ngtcp2 curl
	@${ECHO_MSG} "===> ${d}: $$(${GREP} '^CMAKE_C_FLAGS:' ${BUILD_WRKSRC}/deps/build/${d}/CMakeCache.txt)"
	@for f in ${CFLAGS}; do \
		${GREP} '^CMAKE_C_FLAGS:' ${BUILD_WRKSRC}/deps/build/${d}/CMakeCache.txt | ${GREP} -qF -- "$$f" || \
		{ ${ECHO_MSG} "${d}: built without $$f of the CFLAGS of the port"; exit 1; }; \
	done
.endfor

post-install:
	@${RM} -r ${STAGEDIR}${PREFIX}/lib/CMakeFiles
	@${RM} ${STAGEDIR}${PREFIX}/LICENSE*
	# move curl headers to include/curl-impersonate, before https://github.com/lexiforest/curl-impersonate/pull/300 lands
	@${MV} ${STAGEDIR}${PREFIX}/include/curl/*.h ${STAGEDIR}${PREFIX}/include/curl-impersonate
	@${RMDIR} ${STAGEDIR}${PREFIX}/include/curl
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/bin/curl-impersonate \
		${STAGEDIR}${PREFIX}/lib/libcurl-impersonate.so.4.*
	@${SH} ${.CURDIR:H:H}/tools/hardening-check.sh ${STAGEDIR}${PREFIX}/bin ${STAGEDIR}${PREFIX}/lib
# the library: c-ares, libidn2 and libpsl of azbsd, brotli and zstd of archivers/, all of
# /usr/local/lib by the hints of ldconfig (no run path but ${LOCALBASE}/lib), zlib of the base
# system, no OpenSSL and no nghttp2, nghttp3 or ngtcp2 of a
# package, none of the symbols of what is built in exported, curl_easy_impersonate
# exported; the program: the library, the same run path
.for f in lib/libcurl-impersonate.so.4 bin/curl-impersonate
	@rp="$$(${READELF} -d ${STAGEDIR}${PREFIX}/${f} | ${SED} -n 's/.*[Ll]ibrary r[a-z]*path: \[\(.*\)\].*/\1/p')"; \
	case "$$rp" in "" | "${LOCALBASE}/lib") ;; *) ${ECHO_MSG} "${f}: the run path $$rp (none but ${LOCALBASE}/lib)"; ${FALSE} ;; esac
.endfor
.for l in libcares libbrotlidec libbrotlicommon libidn2 libpsl libzstd libz
	@${READELF} -d ${STAGEDIR}${PREFIX}/lib/libcurl-impersonate.so.4 | ${GREP} -q 'Shared library: \[${l}\.so' || \
		{ ${ECHO_MSG} "lib/libcurl-impersonate.so.4 does not link ${l}"; ${FALSE}; }
.endfor
	@! ${READELF} -d ${STAGEDIR}${PREFIX}/lib/libcurl-impersonate.so.4 | \
		${GREP} -E 'Shared library: \[lib(ssl|crypto|nghttp2|nghttp3|ngtcp2)' || \
		{ ${ECHO_MSG} "lib/libcurl-impersonate.so.4 links a library it has inside"; ${FALSE}; }
	@! ${NM} -D --defined-only ${STAGEDIR}${PREFIX}/lib/libcurl-impersonate.so.4 | \
		${GREP} -E ' (nghttp2_|nghttp3_|ngtcp2_|SSL_|EVP_)' || \
		{ ${ECHO_MSG} "lib/libcurl-impersonate.so.4 exports what it has inside"; ${FALSE}; }
	@${NM} -D --defined-only ${STAGEDIR}${PREFIX}/lib/libcurl-impersonate.so.4 | ${GREP} -q ' curl_easy_impersonate$$' || \
		{ ${ECHO_MSG} "lib/libcurl-impersonate.so.4 does not export curl_easy_impersonate"; ${FALSE}; }
	@${READELF} -d ${STAGEDIR}${PREFIX}/bin/curl-impersonate | ${GREP} -q 'Shared library: \[libcurl-impersonate\.so\.4\]' || \
		{ ${ECHO_MSG} "bin/curl-impersonate does not link libcurl-impersonate.so.4"; ${FALSE}; }

.include <bsd.port.mk>
