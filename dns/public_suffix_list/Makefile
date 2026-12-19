# dns/public_suffix_list of azsupport/ports: the Public Suffix List of Mozilla
# (https://github.com/publicsuffix/list: no releases, a commit of its main) at 12c041c of
# 18.12.2026, in the place of the official port at 73f8cc7 of 31.10.2026, 213 commits behind
# (aZ, 19.12.2026 18:26): the list libpsl (dns/libpsl, which has no list built in and depends
# on this port to run) reads at run time, and with it curl, wget and every package on libcurl;
# the organizational domains of mail/opendmarc too, which reads the file itself (its
# PublicSuffixList: the DMARC record of the organizational domain for a subdomain without one,
# RFC 7489 6.6.3; aZ, 16.12.2026 17:05). Data only, no ELF file: a new list is a new package of
# this port alone, without a new libpsl, curl or opendmarc. The official Makefile as it is but
# the commit, the version, its slave ports (not in this tree) and our lines; until 19.12.2026
# the official port itself (Mk/azbsd-official.mk, its version 20261031 as 261031). The version:
# the date of the commit as YYMMDD. The news of the commits of main after this one: the line
# github publicsuffix/list@main of freebsd/upstream.conf of azsupport/php-src.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	public_suffix_list
PORTVERSION=	261218
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	dns

MAINTAINER=	github@azsupport.com
COMMENT=	Public Suffix List by Mozilla (of azsupport/ports)
WWW=		https://publicsuffix.org/ \
		https://github.com/publicsuffix/list \
		https://github.com/azsupport/ports

LICENSE=	MPL20
LICENSE_FILE=	${WRKSRC}/LICENSE

NO_ARCH=	yes
NO_BUILD=	yes

PORTDATA=	public_suffix_list.dat \
		test_psl.txt

USE_GITHUB=	yes
GH_ACCOUNT=	publicsuffix
GH_PROJECT=	list
GH_TAGNAME=	12c041c

do-install:
	${MKDIR} ${STAGEDIR}${DATADIR}/
	${INSTALL_DATA} ${WRKSRC}/public_suffix_list.dat ${WRKSRC}/tests/test_psl.txt ${STAGEDIR}${DATADIR}/

.include <bsd.port.mk>
