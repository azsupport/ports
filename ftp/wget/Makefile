# ftp/wget: the wget of azsupport/ports in the place of the official ftp/wget (aZ,
# 10.11.2026): the official port with IPv6, IRI and the OpenSSL of security/openssl of this tree,
# IDN (libidn2) and PSL (libpsl) the shared libraries of azbsd (those of curl: the library
# ports dns/libidn2 and dns/libpsl, until 14.12.2026 azbsd/<name> with the run path
# /usr/local/azbsd/lib), and PCRE2 the shared library of devel/pcre2 of
# this tree: our ports link each other's shared libraries (aZ, 10.11.2026), so that
# it takes no package but those of this tree (the official one takes libidn2 and
# libunistring, libpsl, pcre2). The unistring of IRI is the one wget bundles
# (--with-included-libunistring); iconv that of libc (USES=iconv: -DLIBICONV_PLUG, as the
# official ports, for the GNU iconv.h of converters/libiconv in /usr/local/include). Without NLS, NTLM, OPIE
# (the S/KEY logins of FTP: aZ, 19.11.2026, never used), Metalink, the man page
# (MANPAGES of the make.conf of the servers) and the info page.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	wget
DISTVERSION=	1.25.0
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	ftp www
MASTER_SITES=	GNU

MAINTAINER=	github@azsupport.com
COMMENT=	Retrieve files from the Net via HTTP(S) and FTP (of azsupport/ports)
WWW=		https://www.gnu.org/s/wget/ \
		https://github.com/azsupport/ports

LICENSE=	GPLv3+
LICENSE_FILE=	${WRKSRC}/COPYING

LIB_DEPENDS=	libidn2.so:dns/libidn2 \
		libpcre2-8.so:devel/pcre2 \
		libpsl.so:dns/libpsl

USES=		charsetfix cpe iconv pkgconfig ssl tar:lz
CPE_VENDOR=	gnu
USE_CSTD=	c99

GNU_CONFIGURE=	yes
GNU_CONFIGURE_MANPREFIX=	${PREFIX}/share
# libidn2 and libpsl of azbsd and PCRE2 of devel/pcre2 by hand: idn2.h, libpsl.h and pcre2.h
# alone in directories of the work (pre-configure), the libraries by their paths (no
# -L/usr/local/lib for the others), by the hints of ldconfig (no run path); OpenSSL of
# security/openssl of this tree (--with-libssl-prefix)
CONFIGURE_ARGS=	--with-ssl=openssl \
		--with-libssl-prefix=${OPENSSLBASE} \
		--enable-ipv6 \
		--enable-iri \
		--with-included-libunistring \
		--with-libpsl \
		--enable-pcre2 \
		--disable-pcre \
		--disable-nls \
		--disable-ntlm \
		--disable-opie \
		--without-metalink \
		--without-libuuid
CONFIGURE_ENV=	LIBIDN2_CFLAGS="-I${WRKDIR}/idn" \
		LIBIDN2_LIBS="${LOCALBASE}/lib/libidn2.so" \
		LIBPSL_CFLAGS="-I${WRKDIR}/idn" \
		LIBPSL_LIBS="${LOCALBASE}/lib/libpsl.so" \
		PCRE2_CFLAGS="-I${WRKDIR}/pcre2" \
		PCRE2_LIBS="${LOCALBASE}/lib/libpcre2-8.so" \
		ac_cv_path_POD2MAN=no

PLIST_FILES=	bin/wget \
		"@sample etc/wgetrc.sample"

pre-configure:
	@${MKDIR} ${WRKDIR}/pcre2 ${WRKDIR}/idn
	@${LN} -sf ${LOCALBASE}/include/pcre2.h ${WRKDIR}/pcre2/pcre2.h
	@${LN} -sf ${LOCALBASE}/include/idn2.h ${LOCALBASE}/include/libpsl.h ${WRKDIR}/idn/

post-patch:
	${REINPLACE_CMD} -e 's,WGETRC = $$(sysconfdir)/wgetrc,&.sample,' \
		${WRKSRC}/doc/Makefile.in
	${REINPLACE_CMD} -e 's,/usr/local/etc/wgetrc,${PREFIX}/etc/wgetrc,' \
		${WRKSRC}/doc/sample.wgetrc* \
		${WRKSRC}/doc/wget.texi
	${REINPLACE_CMD} \
		-e '/^all: wget.info/ s,wget.info,,' \
		-e '/^all-am:/ s, $$(INFO_DEPS),,' \
		-e '/^install-data-am:/ s, install-info-am,,' \
		${WRKSRC}/doc/Makefile.in

.include <bsd.port.mk>
