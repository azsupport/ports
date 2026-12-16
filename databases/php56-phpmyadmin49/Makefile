# databases/php56-phpmyadmin49 of azsupport/ports: the official databases/phpmyadmin
# (Mk/azbsd-official.mk), phpMyAdmin 4.9.11 for PHP 5.6, the package php56-phpmyadmin49
# (aZ, 19.11.2026: the stable line of phpMyAdmin for each PHP of azbsd). The line 4.9
# is the one for PHP 5.5 to 7.4 (its last release of 08.02.2023); PHP 7.4 and 8.x take the
# line 5.2 of databases/php84-phpmyadmin52 and its slaves. The modules of PHP: those the
# official port requires but mysqli (ctype, filter, iconv, session, xml), those of its
# default options (BZ2, GD, MBSTRING, ZIP, ZLIB), and json and hash, modules in PHP 5.6. No
# mysqli as a dependency: our phpXY-mysqli and phpXY-mysqli-openssl install the same mysqli.so,
# one of the two goes with it. One phpMyAdmin on a server: each package installs into
# www/phpMyAdmin (CONFLICTS_INSTALL of the official port).
# The port and its package were databases/phpmyadmin and php56-phpmyadmin until 07.12.2026:
# the directory with the name of the package, which names the line of phpMyAdmin, 4.9
# (aZ, 07.12.2026 19:21; MOVED); www/phpMyAdmin, its config.inc.php, the owners of its
# files and the ini files of PHP are those of before.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	databases/phpmyadmin
PHP_VER=	56
WITHOUT_PHP_DEPENDS=	yes
USE_PHP=	bz2 ctype filter gd hash iconv json mbstring session xml zip zlib
# config.inc.php.sample and the message of the official port, with the line of
# aZsupport.com: files/ here (identical but for that line)
FILESDIR=	${.CURDIR}/files

# The package php56-phpmyadmin49 (aZ, 21.11.2026: the name with the version of PHP first, as
# php84; 07.12.2026: the line of phpMyAdmin at its end): PKGBASE, and PKGNAME on the command line of make (.MAKEFLAGS), which the
# PKGNAME= of bsd.port.mk does not replace; the conflicts of the official port and
# those of our names (one phpMyAdmin).
PKGBASE=	${PHP_PKGNAMEPREFIX}phpmyadmin49
.MAKEFLAGS:	PKGNAME=$${PHP_PKGNAMEPREFIX}phpmyadmin49-$${PKGVERSION} \
		CONFLICTS_INSTALL="phpMyAdmin-php[0-9][0-9] phpMyAdmin[0-9]-php[0-9][0-9] php[0-9][0-9]-phpmyadmin php[0-9][0-9]-phpmyadmin[0-9][0-9]"

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
