# www/php81-cgi of azsupport/ports: the CGI of PHP 8.1 of azsupport/php-src, a port of its
# own (aZ, 21.11.2026: «давай еще разделим php-cgi и php-fpm на отдельные порты и
# соответственно phpXX-cgi phpXX-fpm и подредактируй название rc.d под новые названия
# в php-fpm»; «тут тоже php84-»): lang/php81 with the SAPI cgi alone (AZBSD_PHP_SAPI), as www/mod_php81 has
# the Apache module. bin/php81-cgi, for a web server that runs PHP as CGI or FastCGI
# programs (suexec and mod_fastcgi of Apache); php.ini and the modules are those of
# php81, which it needs.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

CATEGORIES=	www devel

MAINTAINER=	github@azsupport.com

PHP_PORT=	lang/php81
MASTERDIR=	${.CURDIR}/../../${PHP_PORT}
PKGDIR=		${.CURDIR}
AZBSD_PHP_SAPI=	cgi

OPTIONS_EXCLUDE=	CLI EMBED FPM PHPDBG
OPTIONS_SLAVE=	CGI

# the package php81-cgi: PKGBASE, and PKGNAME on the command line of make (.MAKEFLAGS),
# which the PKGNAME= of bsd.port.mk does not replace
PKGBASE=	php81-cgi
.MAKEFLAGS:	PKGNAME=php81-cgi-$${PKGVERSION}

.include "${MASTERDIR}/Makefile"
