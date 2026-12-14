# security/openssl of azsupport/ports: OpenSSL 3.5, the long-term support branch (upstream support to
# 08.04.2030), to take the place of the OpenSSL of the base system in the packages of this tree (aZ,
# 12.12.2026 18:32: a port of its own, not inside the libraries of azbsd, and everything of ours that
# needs SSL linked to it instead of the base): the ports of USES=ssl take it (DEFAULT_VERSIONS ssl=openssl of
# tools/make.conf.in), azbsd/azbsd and ftp/curl through OPENSSLBASE (tools/azbsd-build.sh,
# tools/curl-build.sh); the world and the kernel keep the OpenSSL of the base system. Why: certificate
# compression (RFC 8879), which the OpenSSL 3.5.9 of the base system of FreeBSD 15.1 cannot do (built
# without zlib, brotli and zstd: OPENSSL_NO_COMP_ALG). The release of the official port, 3.5.10 (the
# pinned commit; main of 12.12.2026).
# The choices, measured on FreeBSD 15.1 (ports/research/261212-openssl-port.md of azsupport/azsupport):
# - the libraries of the official port: libcrypto.so.<N> and libssl.so.<N>, N the OPENSSL_SHLIBVER of
#   its version.mk (17), the file Mk/Uses/ssl.mk reads for a port built with DEFAULT_VERSIONS ssl=openssl,
#   and the symbol versions of upstream, OPENSSL_3.0.0 to OPENSSL_3.5.0. Those of the base system are
#   libcrypto.so.35 and libssl.so.35, whose versions are its own (OPENSSL_1_1_0 to OPENSSL_3_5_0,
#   secure/lib/libcrypto/Version.map): a process with both (ours, and a library of the base that links
#   the base one, such as libarchive, libfetch, libradius or a module of PAM) binds every reference to
#   the library it was linked with;
# - certificate compression: zlib of the base system, brotli and zstd of this tree (archivers/brotli,
#   archivers/zstd), linked (our ports link each other's shared libraries, aZ 10.11.2026); OpenSSL offers
#   and prefers brotli, zlib, zstd in this order (ssl/ssl_lib.c);
# - the options of the base system (crypto/openssl/BSDmakefile of releng/15.1: no ARIA, EGD, IDEA,
#   MDC2, SM2, SM3, SM4; ec_nistp_64_gcc_128, KTLS), so that what works with the OpenSSL of the
#   base works with this one, but no SCTP, which the base builds (aZ, 12.12.2026: nothing of ours
#   uses it; DTLS over SCTP alone needs it); the legacy provider (RC4, which the PHP sites take
#   through the modules phpXY-openssl-legacy; the official port leaves it out by default); not the
#   engine CAPI (the CryptoAPI of Windows; Debian: no-capieng);
# - not built (aZ, 12.12.2026 20:16, «чтобы меньше кода тянуть»): TLS 1.0, TLS 1.1 and DTLS 1.0
#   (no-tls1, no-tls1_1, no-dtls1: RFC 8996 deprecated the three together; OpenSSL 3.5 allows them
#   only at the security level 0, ssl/ssl_cert.c, and its default level is 2, include/openssl/tls1.h:
#   they did not work without @SECLEVEL=0 with the OpenSSL of the base either), only the
#   negotiation of those versions: TLSv1_method() and the like stay (not no-tls1-method), so that
#   what calls them still builds and links; the deprecated elliptic curves of TLS
#   (no-tls-deprecated-ec) and Next Protocol Negotiation (no-nextprotoneg: ALPN replaced it);
#   GOST (no-gost; aZ, 12.12.2026 20:38: «тогда точно не использовал gost, точно вырубай»): the
#   cipher suites of GOST (RFC 9189, Informational, not endorsed by the IETF) for TLS servers that
#   take only those; OpenSSL 3 has no GOST algorithms of its own, they come from the external
#   gost-engine (security/gost-engine of the ports), which this tree does not build: without it
#   the OpenSSL of the base system has no GOST either (it builds the GOST code of libssl only);
#   Certificate Transparency (no-ct; aZ 20:18: «нужен ли ct и gost в реальном сценарии?»): the
#   client checks the SCTs (the browsers with code of their own), and none of the 90 packages of
#   this tree that link OpenSSL calls a function of CT (their undefined symbols, 12.12.2026);
# - OPENSSLDIR /etc/ssl, that of the base system: its openssl.cnf and the certificates of certctl(8)
#   (/etc/ssl/cert.pem, /etc/ssl/certs), as the base OpenSSL reads them; the port installs nothing
#   there (install_sw);
# - no static libraries (one OpenSSL, shared), no documentation, no c_rehash (certctl), no tests; the
#   static libssl.a and libcrypto.a are those of security/openssl-static, this Makefile with
#   AZBSD_OPENSSL_STATIC (below): for ports-mgmt/pkg alone, which links them in, not for the servers;
# - the fix of openSUSE for a NULL read in ocsp_find_signer_sk() (files/); the files of the official
#   port are for other architectures, for OpenSSL 3.0 or for the documentation, and every other patch
#   of Debian, Ubuntu, Fedora, RHEL, openSUSE, Alpine, Arch, Gentoo and pkgsrc is in 3.5.10 or not
#   for this build (db/distro-patches.tsv of azsupport/azsupport).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	openssl
DISTVERSION=	3.5.10
PORTREVISION=	${AZBSD_STAMP:U0}
PORTEPOCH=	1
CATEGORIES=	security devel
MASTER_SITES=	https://github.com/openssl/openssl/releases/download/${DISTNAME}/

MAINTAINER=	github@azsupport.com
.if defined(AZBSD_OPENSSL_STATIC)
COMMENT=	Static libraries of OpenSSL to build ports-mgmt/pkg with (of azsupport/ports)
.else
COMMENT=	TLSv1.3 capable SSL and crypto library (of azsupport/ports)
.endif
WWW=		https://www.openssl.org/ \
		https://github.com/azsupport/ports

LICENSE=	APACHE20
LICENSE_FILE=	${WRKSRC}/LICENSE.txt

ONLY_FOR_ARCHS=	amd64
ONLY_FOR_ARCHS_REASON=	the x86-64 levels of azsupport/ports only (the target BSD-x86_64 of OpenSSL)

.if !defined(AZBSD_OPENSSL_STATIC)
CONFLICTS_INSTALL=	boringssl libressl libressl-devel openssl[34]?
.endif

USES=		cpe perl5
USE_PERL5=	build
.if !defined(AZBSD_OPENSSL_STATIC)
USE_LDCONFIG=	yes
.endif

# brotli and zstd of this tree (aZ, 12.12.2026 20:04: ports of their own, not of azbsd, whose
# libraries are to link this OpenSSL); the static build to build only (its libcrypto.so is not packaged)
.if defined(AZBSD_OPENSSL_STATIC)
BUILD_DEPENDS+=	${LOCALBASE}/lib/libbrotlienc.so:archivers/brotli \
		${LOCALBASE}/lib/libzstd.so:archivers/zstd
.else
LIB_DEPENDS+=	libbrotlienc.so:archivers/brotli \
		libzstd.so:archivers/zstd
.endif

HAS_CONFIGURE=	yes
CONFIGURE_SCRIPT=	Configure
CONFIGURE_ENV=	PERL="${PERL}"
CONFIGURE_ARGS=	BSD-x86_64 \
		--libdir=lib \
		--openssldir=/etc/ssl \
		--prefix=${PREFIX} \
		--with-brotli-include=${LOCALBASE}/include \
		--with-brotli-lib=${LOCALBASE}/lib \
		--with-zstd-include=${LOCALBASE}/include \
		--with-zstd-lib=${LOCALBASE}/lib \
		disable-aria \
		disable-capieng \
		disable-egd \
		disable-idea \
		disable-mdc2 \
		disable-sm2 \
		disable-sm3 \
		disable-sm4 \
		enable-brotli \
		enable-ec_nistp_64_gcc_128 \
		enable-ktls \
		enable-zstd \
		no-ct \
		no-docs \
		no-dtls1 \
		no-gost \
		no-nextprotoneg \
		no-sctp \
		no-tests \
		no-tls-deprecated-ec \
		no-tls1 \
		no-tls1_1 \
		shared \
		zlib

# CNF_LDFLAGS replaces the LDFLAGS Configure writes, and with them the -L of --with-brotli-lib and
# --with-zstd-lib: the -L of ${LOCALBASE}/lib goes here, or the link of libcrypto finds neither
# libbrotli* nor libzstd (the full check 49066854773: "unable to find library -lbrotlienc").
MAKE_ARGS+=	WHOLE_ARCHIVE_FLAG=--whole-archive CNF_LDFLAGS="${LDFLAGS} -L${LOCALBASE}/lib"
MAKE_ENV+=	LIBRPATH="${PREFIX}/lib" GREP_OPTIONS=
INSTALL_TARGET=	install_sw

# OPENSSL_SHLIBVER: that of the official port at the pinned commit, the one Mk/Uses/ssl.mk asks of
# security/openssl (${LOCALBASE}/lib/libcrypto.so.<N>) for DEFAULT_VERSIONS ssl=openssl
.include "${PORTSDIR:U/usr/ports}/security/openssl/version.mk"
PLIST_SUB+=	SHLIBVER=${OPENSSL_SHLIBVER}

PORTSCOUT=	limit:^${DISTVERSION:R:S/./\./g}\.

post-patch:
	${REINPLACE_CMD} 's|SHLIB_VERSION=3|SHLIB_VERSION=${OPENSSL_SHLIBVER}|' ${WRKSRC}/VERSION.dat

post-configure:
	(cd ${WRKSRC} && ${PERL} configdata.pm --dump)

.if defined(AZBSD_OPENSSL_STATIC)
# security/openssl-static: the same build; of what install_sw put into the stage only libssl.a, libcrypto.a and
# the headers stay, moved into lib/openssl-static and include/openssl-static, out of the way of security/openssl
# (the package of each can be installed beside the other); the archives without debug (strip -g keeps the
# symbols a link needs)
post-install:
	${MKDIR} ${WRKDIR}/static-keep
	${MV} ${STAGEDIR}${PREFIX}/lib/libssl.a ${STAGEDIR}${PREFIX}/lib/libcrypto.a \
		${STAGEDIR}${PREFIX}/include/openssl ${WRKDIR}/static-keep/
	${RM} -r ${STAGEDIR}${PREFIX}/bin ${STAGEDIR}${PREFIX}/include ${STAGEDIR}${PREFIX}/lib \
		${STAGEDIR}${PREFIX}/libdata ${STAGEDIR}${PREFIX}/share
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/openssl-static ${STAGEDIR}${PREFIX}/include/openssl-static
	${MV} ${WRKDIR}/static-keep/libssl.a ${WRKDIR}/static-keep/libcrypto.a ${STAGEDIR}${PREFIX}/lib/openssl-static/
	${MV} ${WRKDIR}/static-keep/openssl ${STAGEDIR}${PREFIX}/include/openssl-static/
	${STRIP_CMD} -g ${STAGEDIR}${PREFIX}/lib/openssl-static/libssl.a ${STAGEDIR}${PREFIX}/lib/openssl-static/libcrypto.a
.else
post-install:
	${RM} ${STAGEDIR}${PREFIX}/bin/c_rehash ${STAGEDIR}${PREFIX}/lib/libcrypto.a \
		${STAGEDIR}${PREFIX}/lib/libssl.a
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/bin/openssl \
		${STAGEDIR}${PREFIX}/lib/libcrypto.so.${OPENSSL_SHLIBVER} \
		${STAGEDIR}${PREFIX}/lib/libssl.so.${OPENSSL_SHLIBVER} \
		${STAGEDIR}${PREFIX}/lib/engines-${OPENSSL_SHLIBVER}/*.so \
		${STAGEDIR}${PREFIX}/lib/ossl-modules/legacy.so
.endif

.include <bsd.port.mk>
