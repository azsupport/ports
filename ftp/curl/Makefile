# ftp/curl: the curl of azsupport/ports in the place of the official ftp/curl
# (azbsd/azbsd/Makefile.common), the package curl of tools/build-az.sh
# of azsupport/php-src: bin/curl and lib/libcurl.so.4 (only curl_* exported),
# the libcurl of every package (the PHP module curl, git and the others that link
# libcurl.so: one libcurl, aZ 10.11.2026). Built by tools/curl-build.sh
# (build_curl_program of build-deps.sh of php-src) against the shared libraries of
# azbsd (nghttp2, libidn2, libpsl, libssh2: the library ports www/libnghttp2, dns/libidn2,
# dns/libpsl and security/libssh2 under the official names of their packages, in
# /usr/local/lib: our ports link each other's shared libraries, aZ 10.11.2026; until
# 14.12.2026 the ports azbsd/<name> with the run path /usr/local/azbsd/lib), brotli and zstd
# of archivers/brotli and archivers/zstd and the OpenSSL of
# security/openssl of this tree (aZ, 12.12.2026: ports of their own; USES=ssl) and zlib of
# the base system, with the options of the official port
# (its CONFIGURE_ARGS and default options) and SCP and SFTP, without GSSAPI (the
# libraries of azbsd do not have it). The release is the bundled curl of azbsd
# (azbsd/azbsd/files/curl.conf), with the same patch of the official port
# (azbsd/azbsd/files/curl/curl-<version>.patch, one copy for both), extracted and
# patched by the framework. Compiled by GCC 16 (USES=azgcc; aZ, 27.11.2026 10:07: «да»):
# lib-bench3.sh of 26.11.2026 found libcurl 4.0% faster with it than with clang 23
# (docs/compiler-choice/decision.md of azsupport/azsupport; the program curl within the
# spread): tools/curl-build.sh takes AZBSD_CC, gcc<N> of Mk/Uses/azgcc.mk with
# -static-libgcc, as the CC of its configure, and the flags of GCC of tools/azbsd-build.sh
# (libtool hands no -pie to the link of libcurl.so: bin/curl alone is PIE).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	curl
PORTVERSION=	8.24.0
CATEGORIES=	ftp net www
MASTER_SITES=	https://curl.se/download/ \
		https://github.com/curl/curl/releases/download/curl-${PORTVERSION:S|.|_|g}/

COMMENT=	Command line tool and library for transferring data with URLs (of azsupport/ports)
WWW=		https://curl.se/ \
		https://github.com/azsupport/ports

LICENSE=	MIT
LICENSE_FILE=	${WRKSRC}/COPYING

# the libraries of azbsd libcurl.so.4 links, those of the library ports (their interfaces
# in its hash, tools/build.sh), brotli and zstd of their ports; the patch of curl of
# azbsd/azbsd is in its hash as its EXTRA_PATCHES
BUILD_DEPENDS=	python3:lang/python3
LIB_DEPENDS+=	libbrotlidec.so:archivers/brotli \
		libidn2.so:dns/libidn2 \
		libnghttp2.so:www/libnghttp2 \
		libpsl.so:dns/libpsl \
		libssh2.so:security/libssh2 \
		libzstd.so:archivers/zstd

USES=		azgcc gmake perl5 pkgconfig ssl tar:xz
USE_PERL5=	build

EXTRA_PATCHES=	${.CURDIR:H:H}/azbsd/azbsd/files/curl/curl-${PORTVERSION}.patch

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.common"

do-build:
	@cd ${WRKDIR} && ${SETENV} ${AZBSD_ENV} AZBSD_CC="${CC} -static-libgcc" \
		LOCALBASE=${LOCALBASE} OPENSSLBASE=${OPENSSLBASE} \
		${SH} ${AZBSD_TOOLS}/curl-build.sh ${WRKSRC}

do-install:
	@${AZBSD_COPY_STAGE}

post-install:
	@${AZBSD_PLIST}

.include <bsd.port.mk>
