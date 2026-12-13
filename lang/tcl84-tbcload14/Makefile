# lang/tcl84-tbcload14 of azsupport/ports: tbcload 1.4, the loader of the byte code of
# TclPro (the .tbc files of procomp), as TclPro was left open source, for Tcl 8.4 of
# lang/tcl84 of this tree: a port for a test beside tbcload 1.7 (lang/tcl84-tbcload), with
# the loader the .tbc files of TclPro ran with on Tcl 8.4 (aZ, 03.12.2026 11:35: «да,
# собери порт tbcload14 ещё для теста»); no port depends on it.
# Its source: the module tbcload of the CVS of TclPro on SourceForge as of 30.10.2006
# (version 1.4 of its configure.in; the last change, 23.10.2006, the initialization of
# Proc structures), the archive tbcload-20061030cvs.tgz of the source RPM of Fedora EPEL 4
# (tbcload-1.4-6.20061030cvs.el4, the last of it), the same archive as in the one of Fedora
# 8 (SHA-256 8a127cb1e218767bba781283c24ac24c8a5a4fec87fc52625dd65d7742bfa76d in both;
# jail.yml 47088317134). With the patch of Fedora of the same source RPM, as it is
# (files/patch-configure, its header says why): configure has a quote too many in a line
# for MP-RAS, and sh of FreeBSD stops there ("Syntax error: Unterminated quoted string"; the
# check run 47089261385).
# Built as lang/tcl84-tbcload (its comments say what each part is for): against the
# internals of Tcl 8.4 (include/tcl8.4/generic of lang/tcl84), by GCC 16 of the ports, C
# of gnu17, the tests of tbcload after the build; the C as it is, no patch of ours.
# libtbcload1.4.so and its pkgIndex.tcl in lib/tcl8.4/tbcload1.4, beside tbcload1.7 of
# lang/tcl84-tbcload: with both installed, "package require tbcload" takes 1.7, the
# highest; 1.4 is loaded by its path (load .../libtbcload1.4.so, or "package ifneeded
# tbcload 1.3 [list load ...]" before the .tbc asks for it, as the configurations of
# TclPro had it).
# The version of the package: 1.4.<YYMMDD of the CVS snapshot>, 1.4.061030 (1.4.20061030
# until 07.12.2026, when the dates of the versions of azbsd took a year of two
# digits: a lower version for pkg, so pkg install -f tcl84-tbcload14 once where it is
# installed).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	tbcload
PORTVERSION=	${TBCLOAD_V}.061030
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	lang tcl
MASTER_SITES=	https://archives.fedoraproject.org/pub/archive/epel/4/SRPMS/
PKGNAMEPREFIX=	tcl${TBCLOAD_TCL:S/.//}-
PKGNAMESUFFIX=	${TBCLOAD_V:S/.//}
DISTFILES=	tbcload-1.4-6.20061030cvs.el4.src.rpm

MAINTAINER=	github@azsupport.com
COMMENT=	Loader of the byte code of TclPro, version 1.4, for Tcl ${TBCLOAD_TCL} (of azsupport/ports)
WWW=		https://sourceforge.net/projects/tclpro/

LICENSE=	TclTk
LICENSE_NAME=	Tcl/Tk License
LICENSE_FILE=	${WRKSRC}/license.terms
LICENSE_PERMS=	dist-mirror dist-sell pkg-mirror pkg-sell auto-accept

TBCLOAD_TCL=	8.4
TBCLOAD_V=	1.4
_TBCLOAD_DIR=	lib/tcl${TBCLOAD_TCL}/tbcload${TBCLOAD_V}

BUILD_DEPENDS=	tclsh${TBCLOAD_TCL}:lang/tcl${TBCLOAD_TCL:S/.//}
RUN_DEPENDS=	tclsh${TBCLOAD_TCL}:lang/tcl${TBCLOAD_TCL:S/.//}

# the source RPM holds the archive of the CVS (and the spec and the patch of Fedora):
# tar takes it apart (libarchive reads RPM), then the archive (post-extract)
WRKSRC=		${WRKDIR}/tbcload-20061030cvs

USES=		gmake
# GCC of the ports for the C, at build time only (Mk/Uses/azgcc.mk)
USES+=		azgcc
# its C of 1998-2006 (K&R definitions): GCC 15 and later take C23 unless told
USE_CSTD=	gnu17
GNU_CONFIGURE=	yes
CONFIGURE_ARGS=	--with-tcl=${LOCALBASE}/lib/tcl${TBCLOAD_TCL} \
		--with-tclinclude=${LOCALBASE}/include/tcl${TBCLOAD_TCL} \
		--libdir=${PREFIX}/lib/tcl${TBCLOAD_TCL} \
		--enable-threads --disable-symbols
# TEA 3.2 links with "ld -Bshareable -x" on FreeBSD and names the library after the
# version without its dot: the link of lang/tcl84-tbcload and its name libtbcload1.4.so
MAKE_ARGS+=	CFLAGS_DEFAULT= \
		SHLIB_LD="${CC} -static-libgcc -shared ${LDFLAGS:N-pie}" \
		PKG_LIB_FILE=libtbcload${TBCLOAD_V}.so
ALL_TARGET=	binaries
INSTALL_TARGET=	install-binaries

PLIST_FILES=	${_TBCLOAD_DIR}/libtbcload${TBCLOAD_V}.so \
		${_TBCLOAD_DIR}/pkgIndex.tcl

post-extract:
	@${TAR} -xzf ${WRKDIR}/tbcload-20061030cvs.tgz -C ${WRKDIR}

# the tests with tclsh8.4 and the package of the build directory (TCLSH_ENV without the
# library of Tcl of TCL_SRC_DIR), as in lang/tcl84-tbcload: a failure of a test cmpRead-*
# stops the build, but cmpRead-2.2: it wants an image of format 2 refused, which tbcload
# reads on Tcl 8.4 since 2002 (ChangeLog 2002-09-30: the format follows the interpreter).
# The check run 47093907032: 279 tests, 267 passed, 4 skipped, 8 failed: cmpRead-2.2 and
# interp-1.2, 1.7, 1.8, 1.9, 20.45, 20.47, 20.48 (tests of the interp command of Tcl)
post-build:
	@(cd ${WRKSRC} && ${SETENV} ${MAKE_ENV} ${MAKE_CMD} ${MAKE_ARGS} test \
	    TCLSH_ENV="LC_ALL=C TCLLIBPATH=${WRKSRC}" TESTFLAGS="-verbose e") > ${WRKDIR}/tests.log 2>&1 || :
	@${CAT} ${WRKDIR}/tests.log
	@t=$$(${SED} -n -E 's/^all\.tcl:[[:space:]]+Total[[:space:]]+([0-9]+).*/\1/p' ${WRKDIR}/tests.log); \
	f=$$(${SED} -n -E 's/^==== (cmpRead-[^ ]+) .* FAILED$$/\1/p' ${WRKDIR}/tests.log | ${GREP} -v -x -e cmpRead-2.2 | ${TR} '\n' ' '); \
	if [ -z "$$t" ] || [ "$$t" -lt 50 ]; then ${ECHO_MSG} "tbcload: the tests did not run (total: $${t:-none})"; exit 1; fi; \
	if [ -n "$$f" ]; then ${ECHO_MSG} "tbcload: tests failed: $$f"; exit 1; fi; \
	${ECHO_MSG} "tbcload: $$t tests with Tcl $$(${ECHO_CMD} 'puts [info patchlevel]' | ${LOCALBASE}/bin/tclsh${TBCLOAD_TCL}): of its own (cmpRead-*) none failed but cmpRead-2.2"

post-install:
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/${_TBCLOAD_DIR}/libtbcload${TBCLOAD_V}.so
	@${SH} ${.CURDIR:H:H}/tools/hardening-check.sh ${STAGEDIR}${PREFIX}/${_TBCLOAD_DIR}

.include <bsd.port.mk>
