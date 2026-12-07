# Settings of the overlay azsupport/ports for every port built with
# OVERLAYS=<this tree>: bsd.port.mk includes this file twice (once before and
# once after the port's own settings are processed), so it only adds to lists
# and assigns with ?=.
#
# AZSUPPORT_PREFIX: the shared tree of the package azsupport (origin azsupport/azsupport): lib/ (the
# shared libraries, SONAME and run path ${AZSUPPORT_PREFIX}/lib, no ldconfig hints),
# lib/pkgconfig/, include/, bin/pkg-config and bin/*-config. AZSUPPORT_STATIC: its
# static tree (lib/, include/, bin/pkg-config --static). Our ports use these
# two, never the literal path, and do not define them (aZ, 08.11.2026: the
# prefix is /usr/local/azsupport). Lazy assignments, so that a port may use them in its
# Makefile before this file is read (no := and no .if on them in a port).
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

# azsupport: the category of our own ports that have no place in the official tree
VALID_CATEGORIES+=	azsupport

AZSUPPORT_PREFIX?=	${LOCALBASE}/azsupport
AZSUPPORT_STATIC?=	${AZSUPPORT_PREFIX}/static

# AZSUPPORT_STAMP: the revision of our packages, the time of the build (yymmddhh),
# which the builder (tools/) passes, so that every build is an upgrade; 0
# without it. lang/php74 writes PORTREVISION= ${AZSUPPORT_STAMP:U0}: bsd.port.mk tests
# PORTREVISION before it reads this file.
AZSUPPORT_STAMP?=	0

# AZSUPPORT_HASH: the hash of the port (with its master, Mk/ and its dependencies)
# that the builder computes, kept in the package as the annotation azsupport_hash, so
# that the builder rebuilds a port only when its hash changes. Added once,
# although bsd.port.mk includes this file twice.
.if defined(AZSUPPORT_HASH) && !empty(AZSUPPORT_HASH) && empty(PKG_NOTES:Mazsupport_hash)
PKG_NOTES+=	azsupport_hash
PKG_NOTE_azsupport_hash=	${AZSUPPORT_HASH}
.endif

# AZSUPPORT_VENDOR: who made the packages of this tree (aZ, 04.12.2026: the copyright
# with the link https://azsupport.com everywhere, in the packages too), the annotation
# vendor of every package (pkg info shows it; pkg query '%At %Av') and the build provider
# of PHP 8.1 to 8.4 (lang/php8*: the row "Build Provider" of phpinfo()). bsd.port.mk gives
# create-manifest.sh each annotation quoted for the shell (:Q), which writes it into
# +MANIFEST as a UCL heredoc (<<EOD): the spaces, the parentheses and the colon of the
# value need no quotes here. Added once, although bsd.port.mk includes this file twice.
AZSUPPORT_VENDOR?=	aZsupport.com (https://azsupport.com)
.if empty(PKG_NOTES:Mvendor)
PKG_NOTES+=	vendor
PKG_NOTE_vendor=	${AZSUPPORT_VENDOR}
.endif

# The libraries of ${AZSUPPORT_PREFIX}/lib (azsupport, and the shared ones of ImageMagick7 and
# GraphicsMagick) count as libraries the packages provide: the framework gives
# pkg SHLIB_PROVIDE_PATHS_NATIVE from LIB_DIRS (and USE_LDCONFIG), only /lib,
# /usr/lib and ${LOCALBASE}/lib by default, so pkg 2 refused php74 ("Missing shlib
# libargon2.so.0", run 42514624927). No ldconfig hints for that directory (its
# libraries are found by their run path). Added once, although bsd.port.mk
# includes this file twice.
.if empty(LIB_DIRS:M${AZSUPPORT_PREFIX}/lib)
LIB_DIRS+=	${AZSUPPORT_PREFIX}/lib
.endif

# AZSUPPORT_OVERLAY: this tree (the directory above this Mk/), for the files of Mk/ the targets
# below use
AZSUPPORT_OVERLAY:=	${.PARSEDIR:H}

# The compiler of the ports (aZ, 26.11.2026 16:39: «что под гцц не собираем, то
# собираем цлангом, но не системным, а последним»): clang, clang++, clang-cpp and
# lld of devel/llvm${AZSUPPORT_CLANG} of this tree, the latest release of LLVM (the llvm of
# DEFAULT_VERSIONS in tools/make.conf.in), in the place of the clang 19 of the base
# system, for every port but those GCC builds (USES=azgcc with AZSUPPORT_GCC other than
# no: Mk/Uses/azgcc.mk; USE_GCC) and devel/llvm*, which the clang of the base system
# builds. In the first pass only, before the USES of the port are read:
# - CC, CXX and CPP, and a BUILD_DEPENDS on the port of the compiler; with
#   WITH_CCACHE_BUILD (www/node24, lang/gcc16: ccache between the runs of the builder),
#   CC and CXX are the names clang<N> and clang++<N>, which BINARY_ALIAS makes ccache:
#   the wrappers of ccache (libexec/ccache, first in the PATH: bsd.ccache.mk) serve a
#   compiler called by its name only, and the full path bypassed them (www/node24 of the
#   branch llvm23 compiled without ccache: aZ, 30.11.2026); ccache finds clang<N> in the
#   PATH after its own links;
# - BINARY_ALIAS (the directory of them is first in the PATH of configure and of the
#   build) for what builds call by name: cc, c++, cpp, clang and clang++, and ar,
#   nm, ranlib and ld of LLVM ${AZSUPPORT_CLANG}: the LTO of the ports (WITH_LTO, ThinLTO
#   of mongodb80, x264 of azsupport) puts the bitcode of the compiler into the objects
#   and the archives, which the ar and the lld of LLVM 19 of the base system do not
#   read;
# - AZSUPPORT_TOOLCHAIN_ENV for tools/*-build.sh (AZSUPPORT_CC, AZSUPPORT_CXX,
#   AZSUPPORT_AR, AZSUPPORT_NM, AZSUPPORT_RANLIB), which build without the
#   environment of make;
# - the annotation azsupport_cc, clang<N> (pkg info -A; Mk/Uses/azgcc.mk writes its own);
# - what Mk/Uses/compiler.mk would ask the compiler: its version (it takes the
#   major and the minor only: COMPILER_VERSION ${AZSUPPORT_CLANG}1), its C++ library (libc++
#   of the base system) and the standards it takes, so that make -V says the same
#   before llvm${AZSUPPORT_CLANG} is installed: the builder reads the dependencies of every
#   port before it builds one, and compiler.mk without the compiler would take it
#   for GCC.
# AZSUPPORT_USES: USES the first pass adds to those of the port before they are read, for a
# port of Mk/azsupport-official.mk, whose official Makefile sets USES= after the lines of the
# port: azgcc (Mk/Uses/azgcc.mk) of shells/bash and lang/perl5.42.
# AZSUPPORT_CLANG=base in the Makefile of a port (before bsd.port.pre.mk): the clang of the
# base system instead, the clang 19 of FreeBSD 15.1 (CC, CXX and CPP of sys.mk; its ar, nm,
# ranlib and lld), for what it builds faster than clang 23 and GCC 16 (aZ, 27.11.2026
# 08:43: zstd and lz4, docs/compiler-choice/decision.md of azsupport/azsupport): none of
# the above, no dependency on devel/llvm<N>, AZSUPPORT_TOOLCHAIN_ENV empty (tools/*-build.sh
# take cc), the annotation azsupport_cc clang<N> with N the major version of its cc. The
# libraries of the package azsupport have their list of their own (cc_base of
# tools/azsupport-build.sh). The bitcode of LLVM 19 (LTO) in an archive the lld of LLVM 23
# reads, the converse not.
AZSUPPORT_CLANG?=	${LLVM_DEFAULT}
.if defined(_PREMKINCLUDED) && !defined(_POSTMKINCLUDED) && !defined(_AZSUPPORT_CLANG_DONE)
_AZSUPPORT_CLANG_DONE=	yes
.  if defined(AZSUPPORT_USES) && !empty(AZSUPPORT_USES)
USES+=	${AZSUPPORT_USES}
.  endif
.  if !(${.CURDIR:H:T} == devel && !empty(.CURDIR:T:Mllvm[0-9]*)) && !defined(USE_GCC) && \
	(empty(USES:Mazgcc) || ${AZSUPPORT_GCC:U} == no) && ${AZSUPPORT_CLANG} == base
AZSUPPORT_TOOLCHAIN_ENV=
.    if empty(USES:Mazgcc)
_AZSUPPORT_BASE_CLANG!=	${CC:Ucc} --version 2> /dev/null | sed -n '1s/.*clang version \([0-9][0-9]*\).*/\1/p'
PKG_NOTES+=	azsupport_cc
PKG_NOTE_azsupport_cc=	clang${_AZSUPPORT_BASE_CLANG}
.    endif
.  elif !(${.CURDIR:H:T} == devel && !empty(.CURDIR:T:Mllvm[0-9]*)) && !defined(USE_GCC) && \
	(empty(USES:Mazgcc) || ${AZSUPPORT_GCC:U} == no)
_AZSUPPORT_CLANG_CC=	${LOCALBASE}/bin/clang${AZSUPPORT_CLANG}
_AZSUPPORT_CLANG_CXX=	${LOCALBASE}/bin/clang++${AZSUPPORT_CLANG}
.    if defined(WITH_CCACHE_BUILD) && !defined(NO_CCACHE) && !defined(NOCCACHE)
CC=	clang${AZSUPPORT_CLANG}
CXX=	clang++${AZSUPPORT_CLANG}
BINARY_ALIAS+=	clang${AZSUPPORT_CLANG}=${CCACHE_BIN:U${LOCALBASE}/bin/ccache} \
		clang++${AZSUPPORT_CLANG}=${CCACHE_BIN:U${LOCALBASE}/bin/ccache}
.    else
CC=	${_AZSUPPORT_CLANG_CC}
CXX=	${_AZSUPPORT_CLANG_CXX}
.    endif
CPP=	${LOCALBASE}/bin/clang-cpp${AZSUPPORT_CLANG}
BUILD_DEPENDS+=	clang${AZSUPPORT_CLANG}:devel/llvm${AZSUPPORT_CLANG}
BINARY_ALIAS+=	cc=${_AZSUPPORT_CLANG_CC} c++=${_AZSUPPORT_CLANG_CXX} cpp=${CPP} \
		clang=${_AZSUPPORT_CLANG_CC} clang++=${_AZSUPPORT_CLANG_CXX} \
		ar=${LOCALBASE}/bin/llvm-ar${AZSUPPORT_CLANG} nm=${LOCALBASE}/bin/llvm-nm${AZSUPPORT_CLANG} \
		ranlib=${LOCALBASE}/bin/llvm-ranlib${AZSUPPORT_CLANG} ld=${LOCALBASE}/bin/ld.lld${AZSUPPORT_CLANG}
AZSUPPORT_TOOLCHAIN_ENV=	AZSUPPORT_CC=${_AZSUPPORT_CLANG_CC} AZSUPPORT_CXX=${_AZSUPPORT_CLANG_CXX} \
		AZSUPPORT_AR=${LOCALBASE}/bin/llvm-ar${AZSUPPORT_CLANG} \
		AZSUPPORT_NM=${LOCALBASE}/bin/llvm-nm${AZSUPPORT_CLANG} \
		AZSUPPORT_RANLIB=${LOCALBASE}/bin/llvm-ranlib${AZSUPPORT_CLANG}
.    if empty(USES:Mazgcc)
PKG_NOTES+=	azsupport_cc
PKG_NOTE_azsupport_cc=	clang${AZSUPPORT_CLANG}
.    endif
_AZSUPPORT_CC_HASH:=	${CC:hash}
_AZSUPPORT_CXX_HASH:=	${CXX:hash}
_CCVERSION_${_AZSUPPORT_CC_HASH}=	clang version ${AZSUPPORT_CLANG}.1.0 (devel/llvm${AZSUPPORT_CLANG} of azsupport/ports) Target: x86_64-portbld-freebsd${OSREL}
_CXXINTERNAL_${_AZSUPPORT_CXX_HASH}=	"-lc++"
.    for _s in c89 c99 c11 c17 gnu89 gnu99 gnu11 c++98 c++0x c++11 c++14 c++17 c++20 c++23 c++2b \
	gnu++98 gnu++11 gnu++14 gnu++17 gnu++20 gnu++2b
CC_OUTPUT_${_AZSUPPORT_CC_HASH}_${_s:hash}=	yes
.    endfor
.  else
AZSUPPORT_TOOLCHAIN_ENV=
.  endif
# C: the standard of the compiler (gnu17 of clang 19 and 23), not the C23 that
# autoconf 2.73 prefers (AC_PROG_CC "now prefers C23 if available": -std=gnu23
# when the compiler takes it): clang 23 takes it, and C23 has no old-style (K&R)
# function definitions, which libgd and opendkim have (run 45983139351 of the
# branch llvm23: azsupport and mail/opendkim failed; aZ, 30.11.2026: gnu17 for
# all, C23 where a port asks for it). Only that preference of configure goes: a
# -std of the build of a port stays; tools/*-build.sh get it with
# AZSUPPORT_TOOLCHAIN_ENV
CONFIGURE_ENV+=	ac_cv_prog_cc_c23=no
AZSUPPORT_TOOLCHAIN_ENV+=	ac_cv_prog_cc_c23=no
.endif

# lld writes its output through mmap, and on tmpfs (the work directories of the builder)
# a file written so takes its modification time when it is first looked at (stat, exec),
# not when it was written: a tool a build links and then runs looks newer than what it
# made, and the next make makes that again. www/node24 of the branch llvm23 (aZ,
# 30.11.2026): make install (all) ran its generators again (bytecodes-builtins-list.h of
# V8, node_javascript.cc, the generators linked at 12:46 and 12:39 dated 13:58 and 13:56
# by the make of the stage) and compiled about 1900 files of V8 and node a second time.
# --no-mmap-output-file (lld 19 of the base system and lld of devel/llvm<N>): lld writes
# with write(2), and the time of its output is that of the link. The ports lld links:
# not those with the ld of the binutils of the ports (USE_BINUTILS: lang/gcc16) or GCC
# (USE_GCC, Mk/Uses/azgcc.mk), which has no such option.
.if defined(_POSTMKINCLUDED) && !defined(USE_BINUTILS) && !defined(USE_GCC) && \
	(empty(USES:Mazgcc) || ${AZSUPPORT_GCC:U} == no) && \
	empty(LDFLAGS:M-Wl,--no-mmap-output-file)
LDFLAGS+=	-Wl,--no-mmap-output-file
.endif

# No manual pages, documentation or info pages in our packages (aZ, 20.11.2026: «и доки и
# маны мы не юзаем»; DOCS, MAN3 and MANPAGES were off already, but most ports install
# their manual pages whatever the options, and the package script of postfix chowned the
# manual pages of the main.cf of a server: "chown: /usr/local/man/man1/mailq.1.gz: No such
# file or directory"). azsupport-no-docs, a target of POST_PLIST (990 of the stage: after
# compress-man and the add-plist-* targets), takes out of the stage share/man, man,
# share/doc and share/info of the prefix, the manual directories of MANDIRS under it
# (the man3 of Perl), the empty site_perl/man/man1 and man3 that lang/perl5.* makes and
# etc/man.d (the manpath of those pages), and their lines out of the plist (files, @dir,
# @info and the other keywords). tools/docs-check.sh (tools/build.sh) fails a repository
# with such a file or directory.
.if empty(POST_PLIST:Mazsupport-no-docs)
POST_PLIST+=	azsupport-no-docs
.endif
.if !target(azsupport-no-docs)
azsupport-no-docs:
	@for d in ${MANDIRS:M${PREFIX}/*:S,^${PREFIX}/,,} man share/man share/doc share/info etc/man.d lib/perl5/site_perl/man; do \
		[ ! -e "${STAGEDIR}${PREFIX}/$$d" ] || ${RM} -r "${STAGEDIR}${PREFIX}/$$d"; \
		${SED} -i '' -E -e "\#^(@[^[:space:]]+[[:space:]]+)?(${PREFIX}/)?$$d(/|\$$)#d" ${TMPPLIST}; \
	done
.endif

# No info pages, so no print/indexinfo either (aZ, 24.11.2026 19:31: «а с какого хера
# bash зависимость к indexinfo? и тем более котоой у нас нет?»; 19:35: for every port in
# this file, automake too): bsd.port.mk adds indexinfo:print/indexinfo to RUN_DEPENDS
# and the @info lines of add-plist-info for INFO, both after both inclusions of this
# file, and azsupport-no-docs takes share/info out of every package. INFO set by the port's
# Makefile (that of the official port for Mk/azsupport-official.mk) is undefined here, in both
# passes.
.undef INFO

# The keywords of pkg create for our packages: those of the official tree with those of
# Mk/Keywords over them (pkg takes one directory, PLIST_KEYWORDS_DIR), copied by
# azsupport-keywords in the stage. Mk/Keywords/sample.ucl: @sample without "You may need to
# manually remove ... if it is no longer needed." at an upgrade (see its head).
.if empty(PKG_ENV:MPLIST_KEYWORDS_DIR=*)
PKG_ENV+=	PLIST_KEYWORDS_DIR=${WRKDIR}/azsupport-keywords
.endif
# the files of Mk/ the targets read (not makefiles): in the azsupport_hash of every port
.if empty(AZSUPPORT_HASH_FILES:M${AZSUPPORT_OVERLAY}/Mk/Keywords)
AZSUPPORT_HASH_FILES+=	${AZSUPPORT_OVERLAY}/Mk/Keywords ${AZSUPPORT_OVERLAY}/Mk/azsupport-services.awk
.endif
.if empty(POST_PLIST:Mazsupport-keywords)
POST_PLIST+=	azsupport-keywords
.endif
.if !target(azsupport-keywords)
azsupport-keywords:
	@${MKDIR} ${WRKDIR}/azsupport-keywords
	@${CP} ${KEYWORDS}/*.ucl ${AZSUPPORT_OVERLAY}/Mk/Keywords/*.ucl ${WRKDIR}/azsupport-keywords/
.endif

# The services of a package (aZ, 20.11.2026: at the end of pkg upgrade, the commands that
# restart what was upgraded): an empty directory share/azsupport/services/<service> for each
# rc.d script of the package and for the service its modules belong to (lib/php/<API>
# and etc/php<NN>/conf.d: php_fpm<NN>; libexec/nginx: nginx; libexec/apache24:
# apache24). pkg counts the directories of a package it installs or removes as touched,
# and the trigger of azsupport (azsupport/azsupport/files/azsupport-services.ucl) names the services touched in the
# transaction that rc.conf enables.
.if empty(POST_PLIST:Mazsupport-services)
POST_PLIST+=	azsupport-services
.endif
.if !target(azsupport-services)
azsupport-services:
	@for s in $$(${AWK} -v p="${PREFIX}/" -f ${AZSUPPORT_OVERLAY}/Mk/azsupport-services.awk ${TMPPLIST} | ${SORT} -u); do \
		${MKDIR} ${STAGEDIR}${PREFIX}/share/azsupport/services/$$s; \
		${ECHO_CMD} "@dir share/azsupport/services/$$s" >> ${TMPPLIST}; \
	done
.endif

# The line of aZsupport.com in every configuration file of a package (aZ, 07.12.2026 06:49:
# «правим, все конфиги правим для копирайта, правило», those of the programs too; 06:50: the
# scripts of the users and groups too). azsupport-copyright, a target of POST_PLIST (990 of the
# stage: after the install, the rc.d scripts and the add-plist-* targets), runs
# Mk/azsupport-copyright.sh on the files of the plist under etc/ and /etc, its files *.sample
# and those of its @sample lines, and on users-groups-install.sh and users-groups-deinstall.sh
# of create-users-groups (create-manifest puts them into the scripts of the package): a file
# without a line of aZsupport.com gets "From <AZSUPPORT_CONFIG_FROM>. Distributed by
# aZsupport.com, https://azsupport.com" in the syntax of its comments (the table of that
# script), first or after "#!", "<?php" or the XML declaration; those two scripts the line of
# the FreeBSD ports, whose framework writes them. A port names more files
# (AZSUPPORT_CONFIG_FILES), the syntax of some (AZSUPPORT_CONFIG_SYNTAX, <pattern>:<syntax>)
# and files to leave as they are (AZSUPPORT_CONFIG_SKIP), all relative to PREFIX. The report:
# ${WRKDIR}/azsupport-copyright.txt, a line a file; a file of no known syntax gets no line, is
# printed and fails the test of the packages; a format without comments (JSON) is listed.
AZSUPPORT_CONFIG_FROM?=	${PORTNAME}
.if empty(POST_PLIST:Mazsupport-copyright)
POST_PLIST+=	azsupport-copyright
.endif
.if empty(AZSUPPORT_HASH_FILES:M${AZSUPPORT_OVERLAY}/Mk/azsupport-copyright.sh)
AZSUPPORT_HASH_FILES+=	${AZSUPPORT_OVERLAY}/Mk/azsupport-copyright.sh
.endif
.if !target(azsupport-copyright)
azsupport-copyright:
	@${SETENV} AZSUPPORT_CONFIG_SYNTAX=${AZSUPPORT_CONFIG_SYNTAX:Q} AZSUPPORT_CONFIG_FILES=${AZSUPPORT_CONFIG_FILES:Q} \
		AZSUPPORT_CONFIG_SKIP=${AZSUPPORT_CONFIG_SKIP:Q} TMPDIR=${WRKDIR} \
		${SH} ${AZSUPPORT_OVERLAY}/Mk/azsupport-copyright.sh stage ${STAGEDIR} ${PREFIX} ${TMPPLIST} \
		${AZSUPPORT_CONFIG_FROM:Q} ${WRKDIR} > ${WRKDIR}/azsupport-copyright.txt
	@${SED} -n -E 's/^(unknown|failed) /===>  azsupport-copyright: no line, \1: /p' ${WRKDIR}/azsupport-copyright.txt
.endif

# The compilers of the build named in the files of the package as those of the base system
# (27.11.2026): clang of devel/llvm<N> (above) and GCC of lang/gcc<N> (Mk/Uses/azgcc.mk) are
# build dependencies only, and what a server builds against a package takes the compiler the
# package names (sysconfig of Python, Config of Perl, rbconfig.rb of Ruby, PGXS of
# PostgreSQL, apxs and apr-1-config of Apache and APR, tclConfig.sh, the loadable builtins of
# bash, curl-config, net-snmp-config, configure.xml of ImageMagick), a server has neither.
# azsupport-cc-names, a target of POST_PLIST (after the install), rewrites with
# Mk/azsupport-cc-names.sh the text files of the stage that name them: cc, c++ and cpp, ar,
# nm, ranlib and ld for clang${LLVM_DEFAULT}, clang++${LLVM_DEFAULT}, clang-cpp${LLVM_DEFAULT}
# and the tools of their LLVM, for gcc<N> (with -static-libgcc), g++<N>, cpp<N> and the gcc-ar,
# gcc-nm and gcc-ranlib of GCC; inside the build the cc of the BINARY_ALIAS above is clang of
# devel/llvm<N> again. Not for the compilers themselves (devel/llvm*, lang/gcc*).
# tools/cc-path-check.sh (tools/build.sh) fails a run with a package that names them still.
.if !(${.CURDIR:H:T} == devel && !empty(.CURDIR:T:Mllvm[0-9]*)) && \
	!(${.CURDIR:H:T} == lang && !empty(.CURDIR:T:Mgcc[0-9]*))
.  if empty(POST_PLIST:Mazsupport-cc-names)
POST_PLIST+=	azsupport-cc-names
.  endif
.endif
.if empty(AZSUPPORT_HASH_FILES:M${AZSUPPORT_OVERLAY}/Mk/azsupport-cc-names.sh)
AZSUPPORT_HASH_FILES+=	${AZSUPPORT_OVERLAY}/Mk/azsupport-cc-names.sh
.endif
.if !target(azsupport-cc-names)
azsupport-cc-names:
	@${SETENV} AZSUPPORT_CLANG=${LLVM_DEFAULT} AZSUPPORT_GCC=${AZSUPPORT_GCC:U:M[0-9]*} LOCALBASE=${LOCALBASE} \
		${SH} ${AZSUPPORT_OVERLAY}/Mk/azsupport-cc-names.sh ${STAGEDIR}
.endif
