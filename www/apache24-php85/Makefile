# The Apache module of PHP 8.5 of azsupport/php-src: the official www/mod_php85 of
# freebsd-ports b786be424cfd, as www/apache24-php84 of this tree. The module is
# libphp85.so (see lang/php85/Makefile), so it conflicts with no module of PHP of
# another version, only with the official
# mod_php85 (the same files: CONFLICTS_INSTALL). PHP_PORT for the WARNING of the
# master, as www/apache24-php74.
# The directory was www/mod_php85 until 07.12.2026, named now as its package, apache24-php85
# (aZ, 07.12.2026 19:21; MOVED), as the package was on 22.11.2026 (below).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

CATEGORIES=	www devel
PKGNAMEPREFIX=	mod_

MAINTAINER=	github@azsupport.com

PHP_PORT=	lang/php85
MASTERDIR=	${.CURDIR}/../../${PHP_PORT}

OPTIONS_DEFINE=		AP2FILTER
OPTIONS_EXCLUDE=	CGI CLI EMBED FPM

AP2FILTER_DESC=	Use Apache 2.x filter interface (experimental)

AP2FILTER_CONFIGURE_ON=--with-apxs2filter=${APXS}
AP2FILTER_CONFIGURE_OFF=--with-apxs2=${APXS}

# The package apache24-php85 (aZ, 22.11.2026, for every version: the Apache it is for
# first, as apache24-mod_fastcgi and apache24-suexec, should an apache22 come beside
# it): PKGBASE, and PKGNAME on the command line of make (.MAKEFLAGS), which the
# PKGNAME= of bsd.port.mk does not replace; PKGNAMEPREFIX mod_ stays, by it lang/php85
# builds the module of Apache.
PKGBASE=	apache24-php85
CONFLICTS_INSTALL=	mod_php85
.MAKEFLAGS:	PKGNAME=apache24-php85-$${PKGVERSION}

.include "${MASTERDIR}/Makefile"
