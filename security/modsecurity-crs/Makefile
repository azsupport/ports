# security/modsecurity-crs: OWASP CRS, the Core Rule Set of the rules of ModSecurity, for
# security/modsecurity3 and www/nginx-modsecurity3 of azsupport/ports (aZ,
# 03.12.2026 18:44: «давай как отдельный порт сделаем и собственно будем мониторить их
# репозиторий на обновления»); FreeBSD has no port of it. The minimal archive of each
# release of coreruleset/coreruleset (rules, crs-setup.conf.example, the plugin
# directory, LICENSE: the same files as the tag); a new release is followed by the row
# "release coreruleset" of freebsd/upstream.conf of azsupport/php-src. Everything in
# ${ETCDIR}: crs-setup.conf and the two exclusion files of the rules are made from
# their examples and kept over updates (@sample), the rules and their data replaced.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	modsecurity-crs
DISTVERSION=	4.31.0
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	security www
MASTER_SITES=	https://github.com/coreruleset/coreruleset/releases/download/v${DISTVERSION}/
DISTNAME=	coreruleset-${DISTVERSION}-minimal

MAINTAINER=	github@azsupport.com
COMMENT=	OWASP CRS, the Core Rule Set for ModSecurity (of azsupport/ports)
WWW=		https://coreruleset.org/ \
		https://github.com/coreruleset/coreruleset \
		https://github.com/azsupport/ports

LICENSE=	APACHE20
LICENSE_FILE=	${WRKSRC}/LICENSE

NO_ARCH=	yes
NO_BUILD=	yes

WRKSRC=		${WRKDIR}/coreruleset-${DISTVERSION}
ETCDIR=		${PREFIX}/etc/modsecurity/crs

do-install:
	@${MKDIR} ${STAGEDIR}${ETCDIR}/rules ${STAGEDIR}${ETCDIR}/plugins
	${INSTALL_DATA} ${WRKSRC}/crs-setup.conf.example \
		${STAGEDIR}${ETCDIR}/crs-setup.conf.sample
	${INSTALL_DATA} ${WRKSRC}/rules/*.conf ${WRKSRC}/rules/*.data \
		${STAGEDIR}${ETCDIR}/rules/
.for f in REQUEST-900-EXCLUSION-RULES-BEFORE-CRS RESPONSE-999-EXCLUSION-RULES-AFTER-CRS
	${INSTALL_DATA} ${WRKSRC}/rules/${f}.conf.example \
		${STAGEDIR}${ETCDIR}/rules/${f}.conf.sample
.endfor
	${INSTALL_DATA} ${WRKSRC}/plugins/*.conf ${STAGEDIR}${ETCDIR}/plugins/

.include <bsd.port.mk>
