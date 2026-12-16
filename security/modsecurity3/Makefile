# security/modsecurity3 of azsupport/ports in the place of the official one (its Makefile
# of the pinned commit of tools/build.sh, distinfo, pkg-descr and pkg-plist):
# libmodsecurity 3.0.18, the engine of www/nginx-modsecurity3 (aZ, 03.12.2026 16:30:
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
# 3.0.18 (14.12.2026; the official port 3.0.17), with ModSecurity-nginx 1.0.5 of
# www/nginx-modsecurity3 (aZ, 14.12.2026 21:28: «обновляй», their changes of behaviour taken):
# 18 advisories: bypasses of the rules (GHSA-q794-hcfq-9599 a regex exclusion of
# SecRuleUpdateTarget* left out the same key of other collections, GHSA-367x-ppw2-2mrv
# t:normalizePath dropped segments ending in "..", GHSA-j87m-vm3f-93p4 @pm missed phrases,
# GHSA-xf4x-wc54-3v5x @ipMatch compared up to a NUL, GHSA-vgfq-qpqm-wp66 FILES_TMP_CONTENT
# without its line breaks, GHSA-vpmv-338m-22vx an empty multipart boundary, GHSA-2h3m-xwfc-8qw3
# phase 4 skipped where the body is not inspected, GHSA-36c5-qm92-2fc5 the keys of
# setsid/setuid/initcol unescaped in the :/regex/ selector, GHSA-w9w4-g8f2-6x2w XML and JSON
# uninspected without libxml2 or YAJL: ours has both), time and memory without bound
# (GHSA-67wx-88wj-22fj @rxGlobal on empty matches, GHSA-p77v-w499-wwqp MATCHED_VAR, GHSA-qf32-
# 9h56-9jp3 many cookies, GHSA-7hxp-rxw5-4wmh a rejected Content-Disposition parsed again,
# GHSA-chwp-3pfw-qxhq bodies buffered without a limit), GHSA-686g-x7hq-qvqf a leak of XML
# entities, GHSA-j26w-g42c-6wqm a race in whoAmI(), GHSA-77pg-9cpm-6q99 a crash of @geoLookup
# (GeoIP 1: not ours), GHSA-9346-fcqm-h4vp " unescaped in the log values; libinjection 4.0.0 ->
# 4.0.3 (its XSS fix GHSA-r97g-xfh2-h3jj). Its changes of behaviour, for a server that upgrades
# in pkg-message (the CHANGES of 3.0.18, "Behaviour change"): the body limits not set are
# 128 MB and 512 KB with Reject, phase 2 runs with SecRequestBodyAccess Off, phase 4 for every
# response, a regex exclusion stays in its collection, anchored :/regex/ selectors match, a
# multipart part header error is a REQBODY_ERROR, a failed regex sets TX:MSC_PCRE_ERROR (rule
# 200005 of the sample denies), !@ipMatch matches a value with a NUL; with them, those of
# ModSecurity-nginx 1.0.5 (the two ports change together). Not --enable-regex-dollar-endonly
# (new, the $ of @rx of ModSecurity 2): its default, the $ of 3.x, which the CRS is written for.
# The release archive: the SHA-256 of its .sha256, every file of the tag v3.0.18 (882) and of
# libinjection v4.0.3 (771) the same in it (ports/research/261214/modsecurity of
# azsupport/azsupport).
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	modsecurity
DISTVERSIONPREFIX=	v
DISTVERSION=	3.0.18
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
