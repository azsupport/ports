# www/php85-fpm of azsupport/ports: the FPM of PHP 8.5 of azsupport/php-src, a port of its
# own (aZ, 21.11.2026: «давай еще разделим php-cgi и php-fpm на отдельные порты и
# соответственно phpXX-cgi phpXX-fpm и подредактируй название rc.d под новые названия
# в php-fpm»; «тут тоже php84-»): lang/php85 with the SAPI fpm alone (AZBSD_PHP_SAPI), as www/mod_php85 has
# the Apache module. sbin/php85-fpm; etc/php85/php-fpm.conf by @sample (pid
# /var/run/php85-fpm.pid, log /var/log/php85-fpm.log), its pools in etc/php85/php-fpm.d (the pool www on /var/run/php85-fpm.sock);
# share/php85/fpm/status.html; the rc.d script php85_fpm (php85_fpm_enable, the
# profiles of php85-profile: php85_fpm_profiles). php.ini and the modules are those of
# php85, which it needs.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

CATEGORIES=	www devel

MAINTAINER=	github@azsupport.com

PHP_PORT=	lang/php85
MASTERDIR=	${.CURDIR}/../../${PHP_PORT}
PKGDIR=		${.CURDIR}
FILESDIR=	${.CURDIR}/files
AZBSD_PHP_SAPI=	fpm

OPTIONS_EXCLUDE=	CGI CLI EMBED PHPDBG
OPTIONS_SLAVE=	FPM

# the package php85-fpm: PKGBASE, and PKGNAME on the command line of make (.MAKEFLAGS),
# which the PKGNAME= of bsd.port.mk does not replace
PKGBASE=	php85-fpm
.MAKEFLAGS:	PKGNAME=php85-fpm-$${PKGVERSION}

.include "${MASTERDIR}/Makefile"
