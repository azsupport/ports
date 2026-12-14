# security/modsecurity3 of azsupport/ports in the place of the official one (its Makefile
# of the pinned commit of tools/build.sh, distinfo, pkg-descr and pkg-plist):
# libmodsecurity 3.0.17, the engine of www/nginx-modsecurity3 (aZ, 03.12.2026 16:30:
# «нужно добавить к nginx-devel модуль mod_security, начинай сейчас, это срочно»), on the
# libraries nginx loads already: libxml2 and libmaxminddb of azbsd (textproc/libxml2 and
# net/libmaxminddb, the library ports of this tree, as the official port takes them: one
# copy of each library in the process of nginx, whose core has geoip2 on the same
# libmaxminddb; until 14.12.2026 those of /usr/local/azbsd by Mk/azbsd-libs.mk), the
# libcurl.so of ftp/curl (the one shared libcurl of
# our ports: azbsd has its curl static only), PCRE2 of devel/pcre2 (that of nginx) and
# YAJL of devel/yajl (JSON bodies). As the official port: without LMDB (collections in memory),
# ssdeep and Lua; and without GeoIP 1, which it would take if it found it. Each library
# named (--with-...=yes): one not found stops the configure.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	modsecurity
DISTVERSIONPREFIX=	v
DISTVERSION=	3.0.17
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	security www
MASTER_SITES=	https://github.com/owasp-modsecurity/ModSecurity/releases/download/v${DISTVERSION}/
PKGNAMESUFFIX=	3

MAINTAINER=	github@azsupport.com
COMMENT=	Intrusion detection and prevention engine (of azsupport/ports)
WWW=		https://www.modsecurity.org/

LICENSE=	APACHE20
LICENSE_FILE=	${WRKSRC}/LICENSE

LIB_DEPENDS=	libcurl.so:ftp/curl \
		libpcre2-8.so:devel/pcre2 \
		libyajl.so:devel/yajl

USES=		cpe gmake libtool pkgconfig:build

CPE_VENDOR=	owasp

USE_LDCONFIG=	yes

LIB_DEPENDS+=	libmaxminddb.so:net/libmaxminddb \
		libxml2.so:textproc/libxml2

GNU_CONFIGURE=	yes
CONFIGURE_ARGS=	--with-libxml=yes --with-maxmind=yes --with-curl=yes \
		--with-yajl=yes --with-pcre2=yes \
		--without-lmdb --without-ssdeep --without-lua --without-geoip

INSTALL_TARGET=		install-strip

CONFLICTS_INSTALL=	ap??-mod_security mod_security3

ETCDIR=		${PREFIX}/etc/modsecurity

PLIST_SUB=	SHLIBVER=${DISTVERSION}

post-install:
	@${MKDIR}	${STAGEDIR}${ETCDIR}
	${INSTALL_DATA}	${WRKSRC}/modsecurity.conf-recommended \
		${STAGEDIR}${ETCDIR}/modsecurity.conf.sample
	${INSTALL_DATA} ${WRKSRC}/unicode.mapping \
		${STAGEDIR}${ETCDIR}/unicode.mapping
	@${SH} ${.CURDIR:H:H}/tools/hardening-check.sh ${STAGEDIR}${PREFIX}/lib ${STAGEDIR}${PREFIX}/bin

.include <bsd.port.mk>
