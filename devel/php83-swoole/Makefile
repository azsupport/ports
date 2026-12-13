# PECL swoole for PHP 8.3: its version, the archive of its release on GitHub and the rules
# of the module in Makefile.pecl, its patches in files/, distinfo here
# (lang/php83/Makefile.ext includes Makefile.pecl: AZBSD_PECL)
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)
CATEGORIES=	devel net

MASTERDIR=	${.CURDIR}/../../lang/php83

PKGNAMESUFFIX=	-swoole
AZBSD_PECL=	php83-swoole

# swoole.so never unloaded (-z nodelete): it has thread_local objects with destructors
# (SwooleTG, the std::random_device of its random numbers), which the libc of FreeBSD
# registers for the exit of the thread without holding the module, as glibc does; PHP
# unloads its modules at shutdown, and at the exit the libc skipped them with
# "__cxa_thread_call_dtors: dtr ... from unloaded dso, skipping" on stderr after each
# php run (check-php: runs 45734425567, 45870373659)
LDFLAGS+=	-Wl,-z,nodelete

.include "${MASTERDIR}/Makefile"
