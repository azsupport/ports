# devel/php84-composer: Composer of azsupport/ports for PHP 8.4, in the place of the
# official devel/php-composer (aZ, 15.11.2026), and the master of
# devel/php56-composer, php74, php81, php82, php83, php85 and php86: the official port (its
# modules ctype, filter, intl, mbstring, phar and, by its default CURL, curl; json
# too for 5.6 and 7.4, where it is a module) with the version of PHP in the names, as
# our PHP has it (bin/php84): bin/composer84 runs libexec/composer84.phar with
# bin/php84, so that the Composers of every PHP install side by side (the phar starts
# with "#!/usr/bin/env php", and our PHP has no bin/php). Composer 2.11.4 for PHP
# 7.2.5 and later; for PHP 5.6 the LTS line 2.2 (2.2.34), from the releases of
# Composer on GitHub. 2.11.4 and 2.2.34 (09.12.2026), security releases: 2.11.4 that of
# the official port (freebsd-ports e79c793242, vuxml 010ec7e32c), ahead of the pin
# (2.11.3), GHSA-9hpw-685q-356f (the autoloader of an untrusted project, its code,
# loaded with --no-plugins and --no-scripts to register its scripts as commands); both
# lines: files of Perforce sources below a symbolic link written outside the package,
# archives that unwrap to a linked directory taken, git run with core.fsmonitor or a
# promisor remote of a package or the project, hg with the configuration of the
# project, references starting with a dash passed to VCS commands as options, control
# characters and markup in the output, browse with URLs that are not http(s), the auth
# of a host sent to its other ports, an unvalidated installed.php read by
# InstalledVersions. 2.11.3 and 2.2.33 before (24.11.2026, ahead of the official 2.11.2):
# GHSA-374h-4mh9-7rpm (code run by Composer in a directory whose composer.json and
# vendor directory an attacker prepared, a way around the fix of CVE-2024-24821),
# package metadata rendered as console markup, and the credentials of repository URLs
# in error messages; the file of GitHub and that of getcomposer.org the same (size,
# SHA-256, and the .sha256sum of getcomposer.org; fetch-sums.yml on a runner of aZ,
# 24.11.2026; 2.11.4: the SHA-256 and size of the official distinfo, those of the file
# of GitHub). No openssl module as a dependency, as in the
# official port: phpXY-openssl or phpXY-openssl-legacy, one of the two, for
# packagist.org over HTTPS.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	composer
DISTVERSION?=	2.11.4
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	devel
MASTER_SITES=	https://github.com/composer/composer/releases/download/${DISTVERSION}/ \
		https://getcomposer.org/download/${DISTVERSION}/
PKGNAMEPREFIX=	${PHP_PKGNAMEPREFIX}
DISTNAME=	composer
EXTRACT_SUFX=	.phar
DIST_SUBDIR=	${PORTNAME}-${PORTVERSION}

MAINTAINER=	github@azsupport.com
COMMENT=	Dependency Manager for PHP (of azsupport/ports)
WWW=		https://getcomposer.org/ \
		https://github.com/azsupport/ports

LICENSE=	MIT

PHP_VER?=	84
USES=		cpe php
CPE_VENDOR=	getcomposer
USE_PHP=	ctype filter intl mbstring phar
.if ${PHP_VER} == 56 || ${PHP_VER} == 74
USE_PHP+=	json
.endif
NO_ARCH=	yes
NO_BUILD=	yes
NO_WRKSUBDIR=	yes

SUB_FILES=	composer
SUB_LIST=	PHP=${PREFIX}/bin/php${PHP_VER} \
		PHAR=${PREFIX}/libexec/composer${PHP_VER}.phar
PLIST_FILES=	bin/composer${PHP_VER} \
		libexec/composer${PHP_VER}.phar

OPTIONS_DEFINE=		CURL
OPTIONS_DEFAULT=	CURL
CURL_DESC=	Install the cURL extension for faster downloads
CURL_USE=	PHP=curl

do-extract:
	${MKDIR} ${WRKSRC}/
	${CP} ${_DISTDIR}/composer.phar ${WRKSRC}/

do-install:
	${MKDIR} ${STAGEDIR}${PREFIX}/libexec
	${INSTALL_DATA} ${WRKSRC}/composer.phar ${STAGEDIR}${PREFIX}/libexec/composer${PHP_VER}.phar
	${INSTALL_SCRIPT} ${WRKDIR}/composer ${STAGEDIR}${PREFIX}/bin/composer${PHP_VER}

.include <bsd.port.mk>
