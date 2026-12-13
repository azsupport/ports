# sysutils/libtpms of azsupport/ports in the place of the official one (its Makefile at
# freebsd-ports 3c9affb17b35, pkg-descr, pkg-plist and distinfo): libtpms, the emulated
# TPM of the option TPM of emulators/virtualbox72 (aZ, 26.11.2026 13:09: «Делаем
# его самодостаточным — лишние зависимости убираем, нужные собираем у нас.»), on the
# OpenSSL of security/openssl of this tree (USES=ssl, ssl=openssl of tools/make.conf.in). 0.10.3 ahead of
# the pin of tools/build.sh, which has 0.10.2: a release of the version we have that
# fixes vulnerabilities (the rule of aZ of 04.11.2026), in what a guest sends to its TPM
# and what the TPM state loads: CVE-2026-85769 (a read past the buffer of the state
# being loaded), CVE-2026-6727 (OAEP decoding not in constant time), CVE-2026-6726 (an
# object not cleared when flushed), GHSA-m5jc-r52r-v223 (the state of SMAC),
# GHSA-3j28-cv9j-8gmr (the sizes, strings and hash contexts of the state being
# loaded), GHSA-mj5h-vxqm-vjf9 (an integer overflow by an addition in TPM 1.2),
# GHSA-q844-94j6-gj2p (the number of the MSA list of TPM 1.2), GHSA-627q-vjcr-3fjj
# (CBC input not of whole blocks in TPM 1.2), and more checks of commands and state.
# Back to the official port (Mk/azbsd-official.mk) when the pin has 3c9affb17b35.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	libtpms
DISTVERSIONPREFIX=	v
DISTVERSION=	0.10.3
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	sysutils

MAINTAINER=	github@azsupport.com
COMMENT=	This library provides emulation of a Trusted Platform Module (of azsupport/ports)
WWW=		https://github.com/stefanberger/libtpms

LICENSE=	LIBTPMS
LICENSE_NAME=	LibTPMS
LICENSE_FILE=	${WRKSRC}/LICENSE
LICENSE_PERMS=	dist-mirror dist-sell pkg-mirror pkg-sell auto-accept

USES=		autoreconf cpe gmake libtool pathfix pkgconfig ssl
CPE_VENDOR=	libtpms_project
USE_GITHUB=	yes
GH_ACCOUNT=	stefanberger
USE_LDCONFIG=	yes
GNU_CONFIGURE=	yes
INSTALL_TARGET=	install-strip
PLIST_SUB=	DISTVERSION=${DISTVERSION}

# the OpenSSL of security/openssl: its headers and libraries before those of the base system,
# which the configure of libtpms found (the full check 49101518949, 13.12.2026: libtpms needed
# libcrypto.so.35): CPPFLAGS and LDFLAGS, and LIBCRYPTO_CFLAGS and LIBCRYPTO_LIBS for a
# PKG_CHECK_MODULES of libcrypto (the pkg-config of this tree finds the libcrypto.pc of the base
# system, not of /usr/local: Mk/azbsd-pkg-config.mk); post-stage checks the NEEDED of libtpms
CPPFLAGS+=	-I${OPENSSLINC}
LDFLAGS+=	-L${OPENSSLLIB}
CONFIGURE_ENV+=	LIBCRYPTO_CFLAGS="-I${OPENSSLINC}" LIBCRYPTO_LIBS="-L${OPENSSLLIB} -lcrypto"

post-stage:
	@for f in ${STAGEDIR}${PREFIX}/lib/libtpms.so.*; do \
		[ -f "$$f" ] && [ ! -L "$$f" ] || continue; \
		n="$$(/usr/bin/readelf -d "$$f" | ${SED} -n -E 's/.*NEEDED.*\[(lib(ssl|crypto)\.so\.[0-9]+)\].*/\1/p' | ${SORT} | ${TR} '\n' ' ')"; \
		[ "$$n" = "libcrypto.so.${OPENSSL_SHLIBVER} " ] || \
			{ ${ECHO_MSG} "===>  $${f##*/} links $${n:-no libcrypto}, not libcrypto.so.${OPENSSL_SHLIBVER} of security/openssl alone"; exit 1; }; \
	done

.include <bsd.port.mk>
