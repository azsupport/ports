# The C of the port compiled and linked by GCC of the ports instead of clang
# (Mk/bsd.overlay.mk), GCC a build dependency only: nothing of it is needed at run time. A
# USES of the overlay azsupport/ports (the official tree has no such file),
# for its PHP ports: the masters lang/php56, lang/php74, lang/php81,
# lang/php82, lang/php83 and lang/php84 have it in their USES, so the cores,
# www/mod_php* and the modules php*-<module> (their slaves) are built with it
# (aZ, 09.11.2026: the most speed there is, for 5.6 and the modules too). And the C
# programs GCC 16 builds clearly faster than clang 23 (the measurement of 26-27.11.2026, aZ
# 27.11.2026 08:43: «окей, следуем инфе с тестов»; docs/compiler-choice/decision.md of
# azsupport/azsupport): databases/redis82, mail/procmail, lang/tcl84, sysutils/tmux,
# dns/unbound, lang/ruby34, and shells/bash and lang/perl5.42 (ports of
# Mk/azsupport-official.mk: AZSUPPORT_USES=azgcc, Mk/bsd.overlay.mk); and so the C
# libraries (aZ, 27.11.2026 10:07: «да»): devel/glib20, graphics/cairo, ftp/curl, and
# converters/fribidi and math/mpdecimal (its libmpdec; AZSUPPORT_USES=azgcc).
# A build that hands the -pie of LDFLAGS to the link of a shared library (meson) gets it left
# out there by the wrappers below: GCC would make it a program. With _FORTIFY_SOURCE=2 the <ssp/socket.h> of
# the base system checks the length of an address by __builtin_object_size(address, 1), which
# GCC takes for the member of a union (struct sockaddr, 16 bytes), clang through the inline
# functions of the header for the whole object: getsockname() and the like given a member of
# a union end in __chk_fail() with GCC (the _socket of Python 3.12; the patches of
# devel/glib20 and lang/ruby34).
#
# Why: the Zend VM of PHP 7 and later keeps its frame and its instruction
# pointer in global register variables, which GCC has and clang has not
# (configure: "checking for global register variables support... yes" with GCC
# 16, "no" with clang), and the core with it is HYBRID, not CALL. The
# CLI built with GCC 16.1 of the ports was 33-44% faster than with the base
# clang 19.1.7 of FreeBSD 15.1 for PHP 7.4, 36-38% for 8.3 without OPcache and
# 5-15% with OPcache and its JIT, with the same results of run-tests.php on
# Zend/tests, ext/standard/tests/strings and ext/standard/tests/array (php-src
# tools/bench.sh, run 42582372488; PGO, LTO and clang 23 gave about 5% either
# way, and are not used).
#
# Feature:	azgcc
# Usage:	USES=azgcc
# Valid ARGS:	(none)
#
# AZSUPPORT_GCC: the version of GCC, that of lang/gcc${AZSUPPORT_GCC}. AZSUPPORT_GCC=no in the
# Makefile of a port (before bsd.port.pre.mk): clang of devel/llvm${AZSUPPORT_CLANG}, as without
# this file (Mk/bsd.overlay.mk: the compiler of the ports GCC does not build). The PHP modules with C++ (intl, swoole, openswoole) have AZSUPPORT_GCC=no:
# they link C++ libraries of azsupport built by clang with libc++ (ICU), and g++ would
# link libstdc++ of the gcc package, a library of the ports, so that one
# process would have two C++ runtimes of different ABIs. imagick and gmagick
# too: their configure links the OpenMP runtime of the compiler, which for GCC
# is libgomp of the gcc package.
# AZSUPPORT_GCC_CFLAGS: more flags for the C compiled by GCC, for a port that needs
# them: the errors of GCC 14 and later as warnings for old C (mail/procmail -fpermissive,
# lang/tcl84 -Wno-error=implicit-int and three more; lang/php56 had
# -Wno-error=incompatible-pointer-types until its tarball fixed the three places,
# 09.11.2026).
#
# What it does:
# - USE_GCC=${AZSUPPORT_GCC}:build of the framework (Mk/bsd.gcc.mk): CC, CPP and CXX
#   of lang/gcc${AZSUPPORT_GCC}, the binutils of the ports (USE_BINUTILS, with which
#   GCC assembles and links), both in BUILD_DEPENDS only;
# - not the run path bsd.gcc.mk adds for the libraries of GCC, -Wl,-rpath= and
#   -L ${LOCALBASE}/lib/gcc${AZSUPPORT_GCC} in CFLAGS, CXXFLAGS and LDFLAGS (removed in
#   the post part, after bsd.gcc.mk): the run path of our files is
#   ${AZSUPPORT_PREFIX}/lib only (tools/check-php.sh);
# - -static-libgcc: libgcc and its unwinder linked into each file, no NEEDED
#   libgcc_s.so.1 (/lib has that of the base system, older than that of GCC).
#   In the CC that configure gets, not in LDFLAGS: the libtool 1.5 of PHP
#   passes -static-libgcc of LDFLAGS on to the link of a program only, not to
#   that of a shared library (libphpXY.so, the modules), which it links with
#   that CC; with -c GCC ignores it;
# - -fno-semantic-interposition: with -fPIC GCC takes every exported function
#   of a shared library as one another library may replace at load time, so
#   it neither inlines nor binds the calls of the library to its own exported
#   functions (they go through the PLT); clang does not (it inlines them
#   anyway). For libphpXY.so (mod_php), where every ZEND_API function is
#   exported, and for the modules: Zend/bench.php of PHP 8.3 through a shared
#   libphp 0.330 s without it, 0.322 s with it (-2.4%; micro_bench.php -1.4%;
#   7.4 within the spread), the CLI the same (an executable: no
#   interposition); php-src tools/bench.sh, run 42623798085. Nothing of PHP
#   replaces a function of libphp at load time;
# - the protections of every link, whatever the build does with LDFLAGS: gcc${AZSUPPORT_GCC}
#   and g++${AZSUPPORT_GCC} (the names bsd.gcc.mk gives CC and CXX, which configure and the
#   build find by their PATH) are wrappers in BINARY_LINKDIR, first in that PATH, of those
#   of lang/gcc${AZSUPPORT_GCC}: -fPIE for a compile with no -f[no-]pic or -f[no-]pie of
#   its own, -Wl,-z,relro -Wl,-z,now before the flags of a link (a -z norelro or -z lazy of
#   its own after them wins; none with -r), -pie for the link of a program (not -shared,
#   -static, -r, -nostdlib, -nostartfiles, -no-pie), and -pie out of a link with -shared:
#   GCC links the library as a program then ("Scrt1.o: undefined reference to `main'"; meson
#   and some Makefiles hand the -pie of LDFLAGS to it; the shared objects of prog-bench run
#   45892530935). The GNU ld of the binutils, with which GCC links, gives no RELRO by default
#   and GCC no PIE, where clang and lld of the base system give both: lang/perl5.42,
#   lang/tcl84 and lang/ruby34, whose links take no LDFLAGS, lost RELRO (perl5, tcl84) and
#   PIE (ruby34) when they moved to GCC 16 (the audit of the packages of 04.12.2026 against
#   26.11.2026; aZ 04.12.2026 20:14: «конечно чини и сделай так чтобы не повторялось в
#   будущем и с другими портами и новыми»; the test hardening of the publication checks
#   every package against the last one);
# - -std=gnu17 (USE_CSTD, unless the port has one): GCC 15 and later default
#   to C23, which PHP 7.4 does not build with; gnu17 is the default of the base
#   clang, so the C is that of the builds with clang;
# - STRIPBIN: install -s of the framework (INSTALL_LIB, INSTALL_PROGRAM: the
#   modules, libphpXY.so) with the strip of the binutils of the ports, which
#   keeps the section .comment (the compilers of the objects of the file,
#   "GCC: (FreeBSD Ports Collection) 16.1.0"); the strip of the base system
#   removes it. tools/check-php.sh checks the compiler of the files by it;
# - the annotation azsupport_cc of the package: gcc${AZSUPPORT_GCC}, or clang${AZSUPPORT_CLANG} with
#   AZSUPPORT_GCC=no (pkg info -A; tools/check-php.sh).
#
# MAINTAINER: github@azsupport.com
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

.if !defined(_INCLUDE_USES_AZGCC_MK)
_INCLUDE_USES_AZGCC_MK=	yes

.  if !empty(azgcc_ARGS)
IGNORE=	USES=azgcc takes no arguments
.  endif

AZSUPPORT_GCC?=	16

# the compiler of the package as its annotation azsupport_cc (pkg info -A), which
# tools/check-php.sh compares with the files: gcc16, or clang<N> (devel/llvm<N>,
# Mk/bsd.overlay.mk)
PKG_NOTES+=	azsupport_cc
.  if ${AZSUPPORT_GCC} != no
USE_GCC=	${AZSUPPORT_GCC}:build
PKG_NOTE_azsupport_cc=	gcc${AZSUPPORT_GCC}
.  else
PKG_NOTE_azsupport_cc=	clang${AZSUPPORT_CLANG}
.  endif

_USES_POST+=	azgcc
.endif

.if defined(_POSTMKINCLUDED) && !defined(_INCLUDE_USES_AZGCC_POST_MK)
_INCLUDE_USES_AZGCC_POST_MK=	yes

.  if ${AZSUPPORT_GCC} != no && defined(_GCC_RUNTIME)
CFLAGS:=	${CFLAGS:N-Wl,-rpath=${_GCC_RUNTIME}} -fno-semantic-interposition ${AZSUPPORT_GCC_CFLAGS}
CXXFLAGS:=	${CXXFLAGS:N-Wl,-rpath=${_GCC_RUNTIME}}
LDFLAGS:=	${LDFLAGS:N-Wl,-rpath=${_GCC_RUNTIME}:N-L${_GCC_RUNTIME}}
# the CC of configure (the last CC= of its environment), which writes it into
# the Makefile and the libtool of the build; the make variable CC stays that of
# bsd.gcc.mk, which its BUILD_DEPENDS names
CONFIGURE_ENV+=	CC="${CC} -static-libgcc"
USE_CSTD?=	gnu17
STRIPBIN=	${STRIP_CMD}
.export-env STRIPBIN
_USES_configure+=	165:azgcc-wrappers
azgcc-wrappers:
	@${MKDIR} ${BINARY_LINKDIR}
.    for _t in gcc g++
	@${PRINTF} '%s\n' '#!/bin/sh' \
		'# ${_t}${AZSUPPORT_GCC} of lang/gcc${AZSUPPORT_GCC} with the protections of a link (Mk/Uses/azgcc.mk)' \
		'c= s= n= r= p=' \
		'for a do' \
		'    case "$$a" in' \
		'    -c|-S|-E|-M|-MM) c=1 ;;' \
		'    -shared) s=1 ;;' \
		'    -r) r=1 ;;' \
		'    -static|-static-pie|-nostdlib|-nostartfiles|-no-pie|-nopie) n=1 ;;' \
		'    -fpic|-fPIC|-fpie|-fPIE|-fno-pic|-fno-PIC|-fno-pie|-fno-PIE|-mcmodel=*) p=1 ;;' \
		'    esac' \
		'done' \
		'if [ -n "$$s" ]; then' \
		'    for a do shift; [ "$$a" = -pie ] || set -- "$$@" "$$a"; done' \
		'fi' \
		'f=' \
		'[ -n "$$p" ] || f=-fPIE' \
		'if [ -z "$$c" ] && [ -z "$$r" ]; then' \
		'    f="$$f -Wl,-z,relro -Wl,-z,now"' \
		'    [ -n "$$s" ] || [ -n "$$n" ] || f="$$f -pie"' \
		'fi' \
		'exec ${LOCALBASE}/bin/${_t}${AZSUPPORT_GCC} $$f "$$@"' > ${BINARY_LINKDIR}/${_t}${AZSUPPORT_GCC}
	@${CHMOD} 755 ${BINARY_LINKDIR}/${_t}${AZSUPPORT_GCC}
.    endfor
.  endif
.endif
