# misc/mc: the Midnight Commander of azsupport/ports in the place of the official
# misc/mc (aZ, 10.11.2026), the package mc: the official port of the pinned commit
# (its distfile, distinfo and patches; make patch in the official tree) built by
# tools/mc-build.sh with the configure lines of files/mc.conf (what is on and off,
# and why), against the shared libraries of our ports (aZ, 10.11.2026: our ports
# link each other's shared libraries): GLib of devel/glib20 (mc had a static GLib of
# its own before 11.11.2026) and libssh2 of azsupport (with the OpenSSL of security/openssl
# of this tree), with the run path /usr/local/azsupport/lib. So mc needs the packages azsupport-libssh2,
# azsupport-slang and glib (with pcre2) at run time (the official one needs glib with Python, libssh2,
# gettext-runtime, libiconv, pcre2, libffi, zip, Perl and Python) and libraries of
# the base system (libutil, libz, libcrypto; libtinfow through S-Lang), with the S-Lang
# of azsupport as the screen library (aZ, 20.11.2026: «переходим на libslang2»). zip, jar, 7z, rar and
# ISO 9660 open with files/ubsdtar (tar of the base system) after
# files/archives-bsdtar.patch, the names of a zip of Windows (not UTF-8) in CP866; Perl, Python, zip and GNU diff are no dependencies
# (files/mc.conf: what each of them still gives when it is installed). The other
# files/*.patch: fixes of mc after 4.8.33, of upstream and of Gentoo, Debian, NetBSD
# and Alpine (aZ, 11.11.2026), and ours: mc's own lines out of the history of a tcsh
# subshell (aZ, 12.11.2026); each says where from,
# what and why. mc-build.sh applies them after the patches of the official port, in
# the order of their names.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	mc
DISTVERSION=	4.8.33
CATEGORIES=	misc shells
# the distfiles are those of the official ports (their make fetch in post-fetch)
DISTFILES=

COMMENT=	Midnight Commander, a free Norton Commander clone (of azsupport/ports)
WWW=		https://midnight-commander.org/ \
		https://github.com/azsupport/ports

LICENSE=	GPLv3+

# libssh2 and S-Lang of azsupport and GLib of devel/glib20, to build and to run; the
# tools of the build of mc (gmake, Perl for its help file; autoconf, automake, libtool
# and autopoint for the autoreconf after files/copy-clone-1.patch, which changes
# configure.ac; check for the unit test of that patch: tools/mc-build.sh)
RUN_DEPENDS=	${AZSUPPORT_PREFIX}/lib/libssh2.so:azsupport/libssh2 \
		${AZSUPPORT_PREFIX}/lib/libslang.so:azsupport/slang
LIB_DEPENDS=	libglib-2.0.so:devel/glib20
BUILD_DEPENDS=	${AZSUPPORT_PREFIX}/lib/libssh2.so:azsupport/libssh2 \
		${AZSUPPORT_PREFIX}/lib/libslang.so:azsupport/slang \
		${LOCALBASE}/libdata/pkgconfig/check.pc:devel/check

USES=		autoreconf:build gettext-tools gmake libtool:build perl5 pkgconfig
USE_PERL5=	build

CONFLICTS_INSTALL=	mc6

NO_WRKSUBDIR=	yes

# the version of the official port the script builds, which has to be this one
AZSUPPORT_MC_ENV=	AZSUPPORT_MC_VERSION=${DISTVERSION}

# its configuration files (etc/mc) are key files of GLib and files of mc, whose comments
# are #: the line of aZsupport.com (Mk/azsupport-copyright.sh) with #, never the ; that an
# .ini without comments would get
AZSUPPORT_CONFIG_SYNTAX=	etc/mc/*:hash

.include "${.CURDIR:H:H}/azsupport/azsupport/Makefile.common"

post-fetch:
	@${SETENV} ${AZSUPPORT_ENV} ${AZSUPPORT_MC_ENV} AZSUPPORT_FILESDIR=${FILESDIR} ${SH} ${AZSUPPORT_TOOLS}/mc-build.sh --fetch

do-build:
	@cd ${WRKDIR} && ${SETENV} ${AZSUPPORT_ENV} ${AZSUPPORT_MC_ENV} AZSUPPORT_FILESDIR=${FILESDIR} ${SH} ${AZSUPPORT_TOOLS}/mc-build.sh

do-install:
	@${AZSUPPORT_COPY_STAGE}

post-install:
	@${AZSUPPORT_PLIST}

.include <bsd.port.mk>
