# www/php86-fpm of azsupport/ports: the FPM of PHP 8.6 of azsupport/php-src, a port of its
# own (aZ, 21.11.2026: «давай еще разделим php-cgi и php-fpm на отдельные порты и
# соответственно phpXX-cgi phpXX-fpm и подредактируй название rc.d под новые названия
# в php-fpm»; «тут тоже php84-»): lang/php86 with the SAPI fpm alone (AZBSD_PHP_SAPI), as www/mod_php86 has
# the Apache module. sbin/php86-fpm; etc/php86/php-fpm.conf by @sample (pid
# /var/run/php86-fpm.pid, log /var/log/php86-fpm.log), its pools in etc/php86/php-fpm.d (the pool www on /var/run/php86-fpm.sock);
# share/php86/fpm/status.html; the rc.d script php86_fpm (php86_fpm_enable, the
# profiles of php86-profile: php86_fpm_profiles). php.ini and the modules are those of
# php86, which it needs.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

CATEGORIES=	www devel

MAINTAINER=	github@azsupport.com

PHP_PORT=	lang/php86
MASTERDIR=	${.CURDIR}/../../${PHP_PORT}
PKGDIR=		${.CURDIR}
FILESDIR=	${.CURDIR}/files
AZBSD_PHP_SAPI=	fpm

OPTIONS_EXCLUDE=	CGI CLI EMBED PHPDBG
OPTIONS_SLAVE=	FPM

# the package php86-fpm: PKGBASE, and PKGNAME on the command line of make (.MAKEFLAGS),
# which the PKGNAME= of bsd.port.mk does not replace
PKGBASE=	php86-fpm
.MAKEFLAGS:	PKGNAME=php86-fpm-$${PKGVERSION}

.include "${MASTERDIR}/Makefile"
