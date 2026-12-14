# PECL gearman for PHP 5.6: its version, the archive of its release on GitHub and the rules
# of the module in Makefile.pecl, its patches in files/, distinfo here
# (lang/php56/Makefile.ext includes Makefile.pecl: AZBSD_PECL)
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
CATEGORIES=	devel

MASTERDIR=	${.CURDIR}/../../lang/php56

PKGNAMESUFFIX=	-gearman
AZBSD_PECL=	php56-gearman

# no run path /usr/local/lib, which its config.m4 adds for libgearman
# (PHP_ADD_LIBRARY_WITH_PATH): libgearman.so of devel/libgearman is found there by
# ldconfig, and a module needs no run path (tools/check-php.sh; build.yml 44041486788:
# "the run path is /usr/local/lib:/usr/local/azbsd/lib", the shared tree of azbsd then)
CONFIGURE_ENV+=	PHP_RPATH=no

.include "${MASTERDIR}/Makefile"
