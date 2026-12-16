# lang/tcl86-tbcload of azsupport/ports: tbcload 1.7, the loader of the byte code of
# TclPro (the .tbc files of procomp and tclcompiler), for Tcl 8.6 of lang/tcl86 of this
# tree (aZ, 02.12.2026: an old application loads libtbcload1.4.so of TclPro by its path;
# «давай 1.7 раз она совместима и с 8.4 и 8.6»; the same day: the last Tcl 8.6 alone, so
# no lang/tcl84-tbcload). The last open source of it: lib/tbcload of ActiveState/teapot at
# da0dc90 (12.04.2021; the license of Tcl), the tbcload of TclPro as ActiveState carried it
# on. Built against the internals of Tcl 8.6 (tclInt.h, tclCompile.h of include/tcl8.6: the
# byte code of 8.4, 8.5 and 8.6 by #if), it loads the .tbc files of the format of Tcl 8.0
# to 8.3 and of that of 8.4 and later. In lib/tcl8.6/tbcload1.7: libtbcload1.7.so and its
# pkgIndex.tcl, found by tclsh8.6 by its auto_path (package require tbcload) or loaded by
# that path.
# TEA (its tcl.m4) links a shared object on FreeBSD without LDFLAGS and puts its -O2 after
# the CFLAGS: SHLIB_LD with the LDFLAGS of the framework (RELRO, BIND_NOW; not -pie) and
# no CFLAGS_DEFAULT (the -O3 of the CFLAGS); tools/hardening-check.sh after the install.
# On FreeBSD that tcl.m4 also names the library libtbcload.so.1 (it trims the version by
# a variable that is empty): PKG_LIB_FILE gives it the name it has on other systems,
# libtbcload1.7.so, and pkgIndex.tcl follows.
# files/patch-cmpRead.c: the size of a compiled local by offsetof; CompiledLocal.name is
# a flexible array member in the Tcl 8.6 of today, and sizeof of it does not compile.
# The tests of tbcload (tests/cmpRead.test: the .tbc files of tests/tbc10 against the
# results of their .tcl, and broken byte code) run after the build and stop it on a
# failure of a test of its own (cmpRead-*), but cmpRead-2.2: it takes the format of the
# byte code of Tcl 8.0 to 8.3 (1) for the newest, where a tbcload of 8.4 and later reads 2
# too. Not run: cmpRead-12.26 (procepc2 renames set in the middle of a script: since Tcl
# 8.5 the rest of such a script is evaluated command by command, its own set fails and set
# stays renamed for all that follows). In the C locale: cmpRead-4.5 counts the characters of
# three bytes of a string of the format of Tcl 8.0, which is in the encoding of the system
# (one character in UTF-8). The tests interp-* that fail are those of Tcl 8.0 for its
# interp command, run from interp.tcl and from interp.tbc alike (cmpRead-12.15 compares the
# two and passes): the messages of Tcl 8.6 differ.
# The C compiled by GCC 16 of the ports (USES=azgcc, Mk/Uses/azgcc.mk; a build dependency
# only): prog-bench of 02.12.2026 (the decoding of 34 .tbc files 5000 times in Tcl 8.6)
# against the base clang 19, run 46906498059: GCC 16 -4.5%, clang 23 -2.7%, GCC 16 faster
# than clang 23 by 1.8% by the median, in all 5 rounds; by 2.1% in a shorter run
# (46904496633), in 4 of its 5 rounds. SHLIB_LD with -static-libgcc (the CC of make is
# without it): no NEEDED libgcc_s.so.1.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	tbcload
PORTVERSION=	1.7
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	lang tcl
PKGNAMEPREFIX=	tcl${TBCLOAD_TCL:S/.//}-

MAINTAINER=	github@azsupport.com
COMMENT=	Loader of the byte code of TclPro for Tcl ${TBCLOAD_TCL} (of azsupport/ports)
WWW=		https://github.com/ActiveState/teapot/tree/master/lib/tbcload

LICENSE=	TclTk
LICENSE_NAME=	Tcl/Tk License
LICENSE_FILE=	${WRKSRC}/license.terms
LICENSE_PERMS=	dist-mirror dist-sell pkg-mirror pkg-sell auto-accept

TBCLOAD_TCL=	8.6
_TBCLOAD_DIR=	lib/tcl${TBCLOAD_TCL}/tbcload${PORTVERSION}

BUILD_DEPENDS=	tclsh${TBCLOAD_TCL}:lang/tcl${TBCLOAD_TCL:S/.//}
RUN_DEPENDS=	tclsh${TBCLOAD_TCL}:lang/tcl${TBCLOAD_TCL:S/.//}

USE_GITHUB=	yes
GH_ACCOUNT=	ActiveState
GH_PROJECT=	teapot
GH_TAGNAME=	da0dc90
WRKSRC_SUBDIR=	lib/tbcload

USES=		gmake
# GCC of the ports for the C, at build time only (Mk/Uses/azgcc.mk)
USES+=		azgcc
# its C of 1999-2006 (K&R definitions): GCC 15 and later take C23 unless told
USE_CSTD=	gnu17
GNU_CONFIGURE=	yes
CONFIGURE_ARGS=	--with-tcl=${LOCALBASE}/lib/tcl${TBCLOAD_TCL} \
		--with-tclinclude=${LOCALBASE}/include/tcl${TBCLOAD_TCL} \
		--libdir=${PREFIX}/lib/tcl${TBCLOAD_TCL} \
		--enable-threads --disable-symbols
MAKE_ARGS+=	CFLAGS_DEFAULT= \
		SHLIB_LD="${CC} -static-libgcc -shared ${LDFLAGS:N-pie}" \
		PKG_LIB_FILE=libtbcload${PORTVERSION}.so
ALL_TARGET=	binaries
INSTALL_TARGET=	install-binaries

PLIST_FILES=	${_TBCLOAD_DIR}/libtbcload${PORTVERSION}.so \
		${_TBCLOAD_DIR}/pkgIndex.tcl

# the tests with tclsh8.6 and the package of the build directory (TCLSH_ENV of TEA takes
# the library of Tcl from TCL_SRC_DIR, which tclConfig.sh of the ports makes
# include/tcl8.6); a failure of a test cmpRead-* stops the build, but cmpRead-2.2 (above)
post-build:
	@(cd ${WRKSRC} && ${SETENV} ${MAKE_ENV} ${MAKE_CMD} ${MAKE_ARGS} test \
	    TCLSH_ENV="LC_ALL=C TCLLIBPATH=${WRKSRC}" TESTFLAGS="-verbose e -skip cmpRead-12.26") > ${WRKDIR}/tests.log 2>&1 || :
	@${CAT} ${WRKDIR}/tests.log
	@t=$$(${SED} -n -E 's/^all\.tcl:[[:space:]]+Total[[:space:]]+([0-9]+).*/\1/p' ${WRKDIR}/tests.log); \
	f=$$(${SED} -n -E 's/^==== (cmpRead-[^ ]+) .* FAILED$$/\1/p' ${WRKDIR}/tests.log | ${GREP} -v -x -e cmpRead-2.2 | ${TR} '\n' ' '); \
	if [ -z "$$t" ] || [ "$$t" -lt 50 ]; then ${ECHO_MSG} "tbcload: the tests did not run (total: $${t:-none})"; exit 1; fi; \
	if [ -n "$$f" ]; then ${ECHO_MSG} "tbcload: tests failed: $$f"; exit 1; fi; \
	${ECHO_MSG} "tbcload: $$t tests with Tcl $$(${ECHO_CMD} 'puts [info patchlevel]' | ${LOCALBASE}/bin/tclsh${TBCLOAD_TCL}): of its own (cmpRead-*) none failed but cmpRead-2.2"

post-install:
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/${_TBCLOAD_DIR}/libtbcload${PORTVERSION}.so
	@${SH} ${.CURDIR:H:H}/tools/hardening-check.sh ${STAGEDIR}${PREFIX}/${_TBCLOAD_DIR}

.include <bsd.port.mk>
