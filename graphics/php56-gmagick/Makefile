# PECL gmagick for PHP 5.6: its version, the archive of its release on GitHub and the rules
# of the module in Makefile.pecl, its patches in files/, distinfo here
# (lang/php56/Makefile.ext includes Makefile.pecl: AZBSD_PECL)
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
CATEGORIES=	graphics

MASTERDIR=	${.CURDIR}/../../lang/php56

PKGNAMESUFFIX=	-gmagick
AZBSD_PECL=	php56-gmagick

# GraphicsMagick-config of azbsd, which config.m4 runs, runs pkgconf: the build of
# PHP 5.6 has no USES=pkgconfig of its own (7.4 and later have one), and its
# chroot had no pkgconf (11.11.2026, run 43043682500: "exec: /usr/local/bin/pkgconf:
# not found", then "You need at least GraphicsMagick version 1.1.0"); here, not in
# lang/php56/Makefile.ext, which every port of PHP 5.6 reads (and hashes)
USES=		pkgconfig

.include "${MASTERDIR}/Makefile"
