# lang/tcl84-tbcload of azsupport/ports: tbcload 1.7, the loader of the byte code of
# TclPro (the .tbc files of procomp and tclcompiler), for Tcl 8.4 of lang/tcl84 of this
# tree: a port for a test beside the main Tcl 8.6 (lang/tcl86, lang/tcl86-tbcload); no port
# depends on it (aZ, 03.12.2026 00:15: «давай вернём tcl8.4 для чистого теста? верни порт
# с модулем его»; 00:18: «основным 8.6 оставляем, а 8.4 как дополнительный для теста,
# ничего от него не зависит»). The same port as lang/tcl86-tbcload (its comments say what
# each part is for), with TBCLOAD_TCL 8.4: lib/tbcload of ActiveState/teapot at da0dc90
# (the license of Tcl), built against the internals of Tcl 8.4 (tclInt.h, tclCompile.h of
# include/tcl8.4/generic, which lang/tcl84 installs); libtbcload1.7.so and its
# pkgIndex.tcl in lib/tcl8.4/tbcload1.7, found by tclsh8.4 by its auto_path or loaded by
# that path. The tests of tbcload after the build, as in lang/tcl86-tbcload.
# The C compiled by GCC 16 of the ports (USES=azgcc): prog-bench of 02.12.2026 (the
# decoding of 34 .tbc files 5000 times), run 46906498059, Tcl 8.4.20: against the base
# clang 19 GCC 16 -5.9%, clang 23 -4.1%; GCC 16 faster than clang 23 by 1.9% by the median,
# in all 5 rounds (in one by 0.1%). SHLIB_LD with -static-libgcc: no NEEDED libgcc_s.so.1.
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

TBCLOAD_TCL=	8.4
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

# the tests with tclsh8.4 and the package of the build directory (as in lang/tcl86-tbcload:
# TCLSH_ENV without the library of Tcl of TCL_SRC_DIR); a failure of a test cmpRead-*
# stops the build, but cmpRead-2.2 (lang/tcl86-tbcload says why; cmpRead-12.26 not run)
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
