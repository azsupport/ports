# devel/pcre2 of azsupport/ports: the official port (Mk/azbsd-official.mk), its shared
# libraries in /usr/local/lib for every program of this tree that uses PCRE2 (the
# cores of PHP 7.4 to 8.4 instead of the PCRE2 the fork bundles, Apache, git,
# MariaDB, wget; nginx later), one copy in memory for them all (aZ, 10.11.2026).
# Its defaults: JIT, the static libraries too, pcre2test without line editing; with
# the fix of GHSA-9qww-pwc4-77qq (files/patch-GHSA-9qww-pwc4-77qq).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	devel/pcre2
# GHSA-9qww-pwc4-77qq: the backward scans of pcre2_dfa_match() and of the JIT \X
# bounded by the checked part of a UTF subject, as SUSE carries it (no fix
# upstream). A fix inside the shared library, its headers and ABI as they are: not
# in the hash of the ports that need it (PHP, Apache, git, GLib, MariaDB, wget take
# it at run time), as a fix inside a library of azbsd
EXTRA_PATCHES=	${.CURDIR}/files/patch-GHSA-9qww-pwc4-77qq
AZBSD_HASH_NOT_FOR_DEPENDENTS=	${.CURDIR}/files/patch-GHSA-9qww-pwc4-77qq
# PIE for pcre2grep (tests/ports/hardening of azsupport/azsupport, 12.12.2026: EXEC), as
# devel/yajl: Mk/Features/pie.mk gives a cmake port -DCMAKE_POSITION_INDEPENDENT_CODE alone,
# and CMake links a program with -pie only after check_pie_supported() under the policy
# CMP0083; -pie of a link with -shared (the libraries) is left out by the driver of clang,
# so the libraries stay as they were (PIC, BIND_NOW, RELRO). tools/hardening-check.sh lists
# in the log what lacks a protection (a warning only: PHP, Apache, git and the others of
# this tree need pcre2 to build)
CFLAGS+=	-fPIE -fPIC
LDFLAGS+=	-pie

post-install:
	@${SETENV} HARDENING_CHECK_WARN=yes ${SH} ${.CURDIR:H:H}/tools/hardening-check.sh ${STAGEDIR}${PREFIX}/bin ${STAGEDIR}${PREFIX}/lib

# 10.50 before the pin: the version and distinfo and pkg-plist of the official port at 55a4293eb6 (2026-12-18); a pin at or after that
# commit brings them by itself, then these lines go
.MAKEFLAGS:	DISTVERSION=10.50
DISTINFO_FILE=	${.CURDIR}/distinfo
PLIST=		${.CURDIR}/pkg-plist
.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
