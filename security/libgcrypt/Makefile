# security/libgcrypt of azsupport/ports in the place of the official one (its Makefile at
# freebsd-ports cb0eeb70ab, distinfo, pkg-descr, pkg-plist and files/): Libgcrypt on the
# libgpg-error of security/libgpg-error, which net/libvncserver links (the option GCRYPT,
# its default; aZ, 26.11.2026 13:09: «Делаем его самодостаточным — лишние зависимости
# убираем, нужные собираем у нас.»). STATIC on (the default), DOCS and INFO off
# (tools/make.conf.in), AVX512 off (the default). 1.12.5 ahead of the pin of tools/build.sh,
# which has 1.12.4: the official port has it (cb0eeb70ab, 07.12.2026), and it fixes, in the
# branch we have, the random numbers LibVNCServer takes: read_pool of the CSPRNG clears the
# whole buffer (dev.gnupg.org T8567), GCRYCTL_CLOSE_RANDOM_DEVICE finishes the nonce buffer
# (T8533); and elg_verify rejects a broken public key (T8580), gcry_mpi_invm no NULL
# dereference for a zero. Back to the official port (Mk/azbsd-official.mk) when the pin
# has cb0eeb70ab.
# The post-install of the official port strips lib/libgcrypt.so, a link: the strip of the
# base system (llvm-strip) writes a stripped copy in the place of the link and leaves the
# library libgcrypt.so.20.<x>.<y> as it was, not stripped (build run 45834704428: the debug
# check of tools/debug-check.sh failed). post-stage: the library stripped, the link again.
# Compiled by GCC 16 (USES=azgcc; AZBSD_USES=azgcc when it is the official port again), the
# rule of the choice of the compiler (a C library that gcc16 makes clearly faster:
# docs/compiler-choice/decision.md of azsupport/azsupport; for the ports that came after the
# measurement of 26.11.2026, aZ 08.12.2026 11:06): lib-bench3 (MD5, SHA-1, SHA-2, AES-CBC,
# AES-GCM, ChaCha20-Poly1305, 3DES, the DES of the VNC authentication, a Diffie-Hellman of 2048
# bits, RSA 2048; its options here) faster with gcc16 than with clang 23 by 2.3 % (Intel Xeon
# 6975P-C, ahead in 7 of 7 rounds, lib-bench.yml 48049121134) and 1.4 % (AMD EPYC 9V45, 5 of 7,
# 48049117129); the most in its MD5 of C (-17 %), its assembler (AES-NI, SHA, AVX2) the same.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	libgcrypt
DISTVERSION=	1.12.5
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	security
MASTER_SITES=	GNUPG

MAINTAINER=	github@azsupport.com
COMMENT=	General purpose cryptographic library based on the code from GnuPG (of azsupport/ports)
WWW=		https://www.gnupg.org/software/libgcrypt/index.html

LICENSE=	GPLv2+ LGPL21+
LICENSE_COMB=	multi

BUILD_DEPENDS=	libgpg-error>=1.32:security/libgpg-error
RUN_DEPENDS=	libgpg-error>=1.32:security/libgpg-error

USES=		azgcc cpe libtool pathfix tar:bzip2

CPE_VENDOR=	gnupg
USE_LDCONFIG=	yes

GNU_CONFIGURE=	yes

CFLAGS+=	-pthread

TEST_TARGET=	check

DOCS=		AUTHORS ChangeLog ChangeLog-2011 INSTALL NEWS THANKS TODO \
		doc/HACKING doc/README.apichanges
PORTDOCS=	*

CONFIGURE_ARGS=	--disable-drng-support

OPTIONS_DEFINE=		DOCS INFO STATIC AVX512
OPTIONS_DEFAULT=	DOCS INFO STATIC
OPTIONS_SUB=	yes

AVX512_DESC=		Include AVX512 support for FreeBSD 14 and 15

INFO_EXTRA_PATCHES_OFF=	${PATCHDIR}/extra-patch-no-info
INFO_CONFIGURE_ENV=	MAKEINFO="${MAKEINFO} --no-split"
INFO_INFO=		gcrypt
INFO_USES=	makeinfo

STATIC_CONFIGURE_ENABLE=	static

.include <bsd.port.options.mk>

.if ${ARCH} == "armv6" || ${ARCH} == "armv7"
CONFIGURE_ARGS+=	--disable-jent-support
.endif

.if defined(WITH_DEBUG)
CFLAGS+=	-DWITH_DEBUG
.endif

.if (( ${OSVERSION} >= 1600000 && ${OSVERSION} < 1600017 ) || ( ${OSVERSION} >= 1500000 && ${OSVERSION} < 1501501 ) || ${OSVERSION} < 1404501 ) && ! ${PORT_OPTIONS:MAVX512}
# FreeBSD without llvm21 in base
CONFIGURE_ARGS+=--disable-avx512-support
.elif (( ${OSVERSION} >= 1600000 && ${OSVERSION} < 1600017 ) || ( ${OSVERSION} >= 1500000 && ${OSVERSION} < 1501501 ) || ${OSVERSION} < 1404501 ) && ${PORT_OPTIONS:MAVX512}
USES+=		llvm:min=20
# User wants AVX512 support anyway
.else
# FreeBSD with LLVM21 in base supports AVX512
.endif

post-patch:
	@${RM} ${WRKSRC}/doc/gcrypt.info*
	@${REINPLACE_CMD} -e 's|ALIGN (3)|ALIGN (2)|g' ${WRKSRC}/mpi/i386/*.S

post-install:
	@${STRIP_CMD} ${STAGEDIR}${PREFIX}/lib/${PORTNAME}.so

post-stage:
	@cd ${STAGEDIR}${PREFIX}/lib && l="$$(readlink libgcrypt.so.20)" && [ -f "$$l" ] && [ ! -L "$$l" ] && \
		${STRIP_CMD} "$$l" && ${RM} libgcrypt.so && ${LN} -s "$$l" libgcrypt.so && \
		${ECHO_MSG} "===>  $$l stripped, libgcrypt.so a link to it again"

post-install-DOCS-on:
	@${MKDIR} ${STAGEDIR}${DOCSDIR}
	cd ${WRKSRC} && ${INSTALL_DATA} ${DOCS} ${STAGEDIR}${DOCSDIR}

.include <bsd.port.mk>
