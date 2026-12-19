# Settings of the overlay azsupport/ports for every port built with
# OVERLAYS=<this tree>: bsd.port.mk includes this file twice (once before and
# once after the port's own settings are processed), so it only adds to lists
# and assigns with ?=.
#
# AZBSD_PREFIX: the prefix of the shared libraries of azbsd, LOCALBASE (aZ, 14.12.2026 12:40:
# «заменяем официальные пакеты на свои и расковыриваем azbsd либ порт на порты свои»): each
# the port of its official origin with the official name of its package
# (azbsd/azbsd/Makefile.lib), its libraries in ${LOCALBASE}/lib with the hints of ldconfig,
# its manifest in ${AZBSD_PREFIX}/share/azbsd/interface (tools/build.sh); until then the
# shared tree /usr/local/azbsd (aZ, 08.11.2026), the packages azbsd-<name> with the run path
# /usr/local/azbsd/lib. A port names a library of azbsd as the official ports do, by
# LIB_DEPENDS on its origin. AZBSD_STATIC: the static tree of the frozen azbsd/azbsd
# (/usr/local/azbsd/static: aZ 14.12.2026 12:42, «пока замораживаем проект»), which no port of
# the builds needs. Our ports and tools use these two, never the literal paths, and do not
# define them. Lazy assignments, so that a port may use them in its Makefile before this file
# is read (no := and no .if on them in a port).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

# azbsd: the category of our own ports that have no place in the official tree
VALID_CATEGORIES+=	azbsd

AZBSD_PREFIX?=	${LOCALBASE}
AZBSD_STATIC?=	${LOCALBASE}/azbsd/static

# AZBSD_STAMP: the revision of our packages, the time of the build (yymmddhh),
# which the builder (tools/) passes, so that every build is an upgrade; 0
# without it. lang/php74 writes PORTREVISION= ${AZBSD_STAMP:U0}: bsd.port.mk tests
# PORTREVISION before it reads this file.
AZBSD_STAMP?=	0

# AZBSD_HASH: the hash of the port (with its master, Mk/ and its dependencies)
# that the builder computes, kept in the package as the annotation azbsd_hash, so
# that the builder rebuilds a port only when its hash changes. Added once,
# although bsd.port.mk includes this file twice.
.if defined(AZBSD_HASH) && !empty(AZBSD_HASH) && empty(PKG_NOTES:Mazbsd_hash)
PKG_NOTES+=	azbsd_hash
PKG_NOTE_azbsd_hash=	${AZBSD_HASH}
.endif

# AZBSD_VENDOR: who made the packages of this tree (aZ, 04.12.2026: the copyright
# with the link https://azsupport.com everywhere, in the packages too), the annotation
# vendor of every package (pkg info shows it; pkg query '%At %Av') and the build provider
# of PHP 8.1 to 8.4 (lang/php8*: the row "Build Provider" of phpinfo()). bsd.port.mk gives
# create-manifest.sh each annotation quoted for the shell (:Q), which writes it into
# +MANIFEST as a UCL heredoc (<<EOD): the spaces, the parentheses and the colon of the
# value need no quotes here. Added once, although bsd.port.mk includes this file twice.
AZBSD_VENDOR?=	aZBSD.com (https://azbsd.com), aZsupport.com (https://azsupport.com)
.if empty(PKG_NOTES:Mvendor)
PKG_NOTES+=	vendor
PKG_NOTE_vendor=	${AZBSD_VENDOR}
.endif

# AZBSD_OVERLAY: this tree (the directory above this Mk/), for the files of Mk/ the targets
# below use
AZBSD_OVERLAY:=	${.PARSEDIR:H}

# The users and groups of aZBSD: UIDs and GIDs at the top of this tree (a line of
# master.passwd(5) or of group(5) a name, as those of the ports tree of FreeBSD), before
# those of FreeBSD: do-users-groups.sh takes the first line of a name in the files of
# UID_FILES and GID_FILES in their order. The ports keep no UIDs and GIDs of their own. In
# the first pass, after bsd.port.mk set them (FILESDIR and PORTSDIR are known then), once;
# the two files are in the azbsd_hash of the ports with USERS or GROUPS (second pass).
.if defined(_PREMKINCLUDED) && !defined(_POSTMKINCLUDED) && \
	empty(UID_FILES:M${AZBSD_OVERLAY}/UIDs)
UID_FILES:=	${AZBSD_OVERLAY}/UIDs ${UID_FILES}
GID_FILES:=	${AZBSD_OVERLAY}/GIDs ${GID_FILES}
.endif
.if defined(_POSTMKINCLUDED) && (!empty(USERS) || !empty(GROUPS)) && \
	empty(AZBSD_HASH_FILES:M${AZBSD_OVERLAY}/UIDs)
AZBSD_HASH_FILES+=	${AZBSD_OVERLAY}/UIDs ${AZBSD_OVERLAY}/GIDs
.endif

# The compiler of the ports (aZ, 26.11.2026 16:39: «что под гцц не собираем, то
# собираем цлангом, но не системным, а последним»): clang, clang++, clang-cpp and
# lld of devel/llvm${AZBSD_CLANG} of this tree, the latest release of LLVM (the llvm of
# DEFAULT_VERSIONS in tools/make.conf.in), in the place of the clang 19 of the base
# system, for every port but those GCC builds (USES=azgcc with AZBSD_GCC other than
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
#   nm, ranlib and ld of LLVM ${AZBSD_CLANG}: the LTO of the ports (WITH_LTO, ThinLTO
#   of mongodb80, x264 of azbsd) puts the bitcode of the compiler into the objects
#   and the archives, which the ar and the lld of LLVM 19 of the base system do not
#   read;
# - AZBSD_TOOLCHAIN_ENV for tools/*-build.sh (AZBSD_CC, AZBSD_CXX,
#   AZBSD_AR, AZBSD_NM, AZBSD_RANLIB), which build without the
#   environment of make;
# - the annotation azbsd_cc, clang<N> (pkg info -A; Mk/Uses/azgcc.mk writes its own);
# - what Mk/Uses/compiler.mk would ask the compiler: its version (it takes the
#   major and the minor only: COMPILER_VERSION ${AZBSD_CLANG}1), its C++ library (libc++
#   of the base system) and the standards it takes, so that make -V says the same
#   before llvm${AZBSD_CLANG} is installed: the builder reads the dependencies of every
#   port before it builds one, and compiler.mk without the compiler would take it
#   for GCC.
# AZBSD_USES: USES the first pass adds to those of the port before they are read, for a
# port of Mk/azbsd-official.mk, whose official Makefile sets USES= after the lines of the
# port: azgcc (Mk/Uses/azgcc.mk) of shells/bash and lang/perl5.42.
# AZBSD_CLANG=base in the Makefile of a port (before bsd.port.pre.mk): the clang of the
# base system instead, the clang 19 of FreeBSD 15.1 (CC, CXX and CPP of sys.mk; its ar, nm,
# ranlib and lld), for what it builds faster than clang 23 and GCC 16 (aZ, 27.11.2026
# 08:43: zstd and lz4, docs/compiler-choice/decision.md of azsupport/azsupport): none of
# the above, no dependency on devel/llvm<N>, AZBSD_TOOLCHAIN_ENV empty (tools/*-build.sh
# take cc), the annotation azbsd_cc clang<N> with N the major version of its cc. The
# libraries of the package azbsd have their list of their own (cc_base of
# tools/azbsd-build.sh). The bitcode of LLVM 19 (LTO) in an archive the lld of LLVM 23
# reads, the converse not.
AZBSD_CLANG?=	${LLVM_DEFAULT}
.if defined(_PREMKINCLUDED) && !defined(_POSTMKINCLUDED) && !defined(_AZBSD_CLANG_DONE)
_AZBSD_CLANG_DONE=	yes
.  if defined(AZBSD_USES) && !empty(AZBSD_USES)
USES+=	${AZBSD_USES}
.  endif
.  if !(${.CURDIR:H:T} == devel && !empty(.CURDIR:T:Mllvm[0-9]*)) && !defined(USE_GCC) && \
	(empty(USES:Mazgcc) || ${AZBSD_GCC:U} == no) && ${AZBSD_CLANG} == base
AZBSD_TOOLCHAIN_ENV=
.    if empty(USES:Mazgcc)
_AZBSD_BASE_CLANG!=	${CC:Ucc} --version 2> /dev/null | sed -n '1s/.*clang version \([0-9][0-9]*\).*/\1/p'
PKG_NOTES+=	azbsd_cc
PKG_NOTE_azbsd_cc=	clang${_AZBSD_BASE_CLANG}
.    endif
.  elif !(${.CURDIR:H:T} == devel && !empty(.CURDIR:T:Mllvm[0-9]*)) && !defined(USE_GCC) && \
	(empty(USES:Mazgcc) || ${AZBSD_GCC:U} == no)
_AZBSD_CLANG_CC=	${LOCALBASE}/bin/clang${AZBSD_CLANG}
_AZBSD_CLANG_CXX=	${LOCALBASE}/bin/clang++${AZBSD_CLANG}
.    if defined(WITH_CCACHE_BUILD) && !defined(NO_CCACHE) && !defined(NOCCACHE)
CC=	clang${AZBSD_CLANG}
CXX=	clang++${AZBSD_CLANG}
BINARY_ALIAS+=	clang${AZBSD_CLANG}=${CCACHE_BIN:U${LOCALBASE}/bin/ccache} \
		clang++${AZBSD_CLANG}=${CCACHE_BIN:U${LOCALBASE}/bin/ccache}
.    else
CC=	${_AZBSD_CLANG_CC}
CXX=	${_AZBSD_CLANG_CXX}
.    endif
CPP=	${LOCALBASE}/bin/clang-cpp${AZBSD_CLANG}
BUILD_DEPENDS+=	clang${AZBSD_CLANG}:devel/llvm${AZBSD_CLANG}
BINARY_ALIAS+=	cc=${_AZBSD_CLANG_CC} c++=${_AZBSD_CLANG_CXX} cpp=${CPP} \
		clang=${_AZBSD_CLANG_CC} clang++=${_AZBSD_CLANG_CXX} \
		ar=${LOCALBASE}/bin/llvm-ar${AZBSD_CLANG} nm=${LOCALBASE}/bin/llvm-nm${AZBSD_CLANG} \
		ranlib=${LOCALBASE}/bin/llvm-ranlib${AZBSD_CLANG} ld=${LOCALBASE}/bin/ld.lld${AZBSD_CLANG}
AZBSD_TOOLCHAIN_ENV=	AZBSD_CC=${_AZBSD_CLANG_CC} AZBSD_CXX=${_AZBSD_CLANG_CXX} \
		AZBSD_AR=${LOCALBASE}/bin/llvm-ar${AZBSD_CLANG} \
		AZBSD_NM=${LOCALBASE}/bin/llvm-nm${AZBSD_CLANG} \
		AZBSD_RANLIB=${LOCALBASE}/bin/llvm-ranlib${AZBSD_CLANG}
.    if empty(USES:Mazgcc)
PKG_NOTES+=	azbsd_cc
PKG_NOTE_azbsd_cc=	clang${AZBSD_CLANG}
.    endif
_AZBSD_CC_HASH:=	${CC:hash}
_AZBSD_CXX_HASH:=	${CXX:hash}
_CCVERSION_${_AZBSD_CC_HASH}=	clang version ${AZBSD_CLANG}.1.0 (devel/llvm${AZBSD_CLANG} of azsupport/ports) Target: x86_64-portbld-freebsd${OSREL}
_CXXINTERNAL_${_AZBSD_CXX_HASH}=	"-lc++"
.    for _s in c89 c99 c11 c17 gnu89 gnu99 gnu11 c++98 c++0x c++11 c++14 c++17 c++20 c++23 c++2b \
	gnu++98 gnu++11 gnu++14 gnu++17 gnu++20 gnu++2b
CC_OUTPUT_${_AZBSD_CC_HASH}_${_s:hash}=	yes
.    endfor
.  else
AZBSD_TOOLCHAIN_ENV=
.  endif
# C: the standard of the compiler (gnu17 of clang 19 and 23), not the C23 that
# autoconf 2.73 prefers (AC_PROG_CC "now prefers C23 if available": -std=gnu23
# when the compiler takes it): clang 23 takes it, and C23 has no old-style (K&R)
# function definitions, which libgd and opendkim have (run 45983139351 of the
# branch llvm23: azbsd and mail/opendkim failed; aZ, 30.11.2026: gnu17 for
# all, C23 where a port asks for it). Only that preference of configure goes: a
# -std of the build of a port stays; tools/*-build.sh get it with
# AZBSD_TOOLCHAIN_ENV
CONFIGURE_ENV+=	ac_cv_prog_cc_c23=no
AZBSD_TOOLCHAIN_ENV+=	ac_cv_prog_cc_c23=no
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
	(empty(USES:Mazgcc) || ${AZBSD_GCC:U} == no) && \
	empty(LDFLAGS:M-Wl,--no-mmap-output-file)
LDFLAGS+=	-Wl,--no-mmap-output-file
.endif

# No manual pages, documentation or info pages in our packages (aZ, 20.11.2026: «и доки и
# маны мы не юзаем»; DOCS, MAN3 and MANPAGES were off already, but most ports install
# their manual pages whatever the options, and the package script of postfix chowned the
# manual pages of the main.cf of a server: "chown: /usr/local/man/man1/mailq.1.gz: No such
# file or directory"). azbsd-no-docs, a target of POST_PLIST (990 of the stage: after
# compress-man and the add-plist-* targets), takes out of the stage share/man, man,
# share/doc and share/info of the prefix, the manual directories of MANDIRS under it
# (the man3 of Perl), the empty site_perl/man/man1 and man3 that lang/perl5.* makes and
# etc/man.d (the manpath of those pages), and their lines out of the plist (files, @dir,
# @info and the other keywords). tools/docs-check.sh (tools/build.sh) fails a repository
# with such a file or directory.
.if empty(POST_PLIST:Mazbsd-no-docs)
POST_PLIST+=	azbsd-no-docs
.endif
.if !target(azbsd-no-docs)
azbsd-no-docs:
	@for d in ${MANDIRS:M${PREFIX}/*:S,^${PREFIX}/,,} man share/man share/doc share/info etc/man.d lib/perl5/site_perl/man; do \
		[ ! -e "${STAGEDIR}${PREFIX}/$$d" ] || ${RM} -r "${STAGEDIR}${PREFIX}/$$d"; \
		${SED} -i '' -E -e "\#^(@[^[:space:]]+[[:space:]]+)?(${PREFIX}/)?$$d(/|\$$)#d" ${TMPPLIST}; \
	done
.endif

# No info pages, so no print/indexinfo either (aZ, 24.11.2026 19:31: «а с какого хера
# bash зависимость к indexinfo? и тем более котоой у нас нет?»; 19:35: for every port in
# this file, automake too): bsd.port.mk adds indexinfo:print/indexinfo to RUN_DEPENDS
# and the @info lines of add-plist-info for INFO, both after both inclusions of this
# file, and azbsd-no-docs takes share/info out of every package. INFO set by the port's
# Makefile (that of the official port for Mk/azbsd-official.mk) is undefined here, in both
# passes.
.undef INFO

# The keywords of pkg create for our packages: those of the official tree with those of
# Mk/Keywords over them (pkg takes one directory, PLIST_KEYWORDS_DIR), copied by
# azbsd-keywords in the stage. Mk/Keywords/sample.ucl: @sample without "You may need to
# manually remove ... if it is no longer needed." at an upgrade (see its head).
.if empty(PKG_ENV:MPLIST_KEYWORDS_DIR=*)
PKG_ENV+=	PLIST_KEYWORDS_DIR=${WRKDIR}/azbsd-keywords
.endif
# the files of Mk/ the targets read (not makefiles): in the azbsd_hash of every port
.if empty(AZBSD_HASH_FILES:M${AZBSD_OVERLAY}/Mk/Keywords)
AZBSD_HASH_FILES+=	${AZBSD_OVERLAY}/Mk/Keywords ${AZBSD_OVERLAY}/Mk/azbsd-services.awk
.endif
.if empty(POST_PLIST:Mazbsd-keywords)
POST_PLIST+=	azbsd-keywords
.endif
.if !target(azbsd-keywords)
azbsd-keywords:
	@${MKDIR} ${WRKDIR}/azbsd-keywords
	@${CP} ${KEYWORDS}/*.ucl ${AZBSD_OVERLAY}/Mk/Keywords/*.ucl ${WRKDIR}/azbsd-keywords/
.endif

# The services of a package (aZ, 20.11.2026: at the end of pkg upgrade, the commands that
# restart what was upgraded): an empty directory share/azbsd/services/<service> for each
# rc.d script of the package and for the service its modules belong to (lib/php/<API>
# and etc/php<NN>/conf.d: php_fpm<NN>; libexec/nginx: nginx; libexec/apache24:
# apache24). pkg counts the directories of a package it installs or removes as touched,
# and the trigger of azbsd (azbsd/azbsd/files/azbsd-services.ucl) names the services touched in the
# transaction that rc.conf enables.
.if empty(POST_PLIST:Mazbsd-services)
POST_PLIST+=	azbsd-services
.endif
.if !target(azbsd-services)
azbsd-services:
	@for s in $$(${AWK} -v p="${PREFIX}/" -f ${AZBSD_OVERLAY}/Mk/azbsd-services.awk ${TMPPLIST} | ${SORT} -u); do \
		${MKDIR} ${STAGEDIR}${PREFIX}/share/azbsd/services/$$s; \
		${ECHO_CMD} "@dir share/azbsd/services/$$s" >> ${TMPPLIST}; \
	done
.endif

# The line of aZsupport.com in every configuration file of a package (aZ, 07.12.2026 06:49:
# «правим, все конфиги правим для копирайта, правило», those of the programs too; 06:50: the
# scripts of the users and groups too). azbsd-copyright, a target of POST_PLIST (990 of the
# stage: after the install, the rc.d scripts and the add-plist-* targets), runs
# Mk/azbsd-copyright.sh on the files of the plist under etc/ and /etc, its files *.sample
# and those of its @sample lines, and on users-groups-install.sh and users-groups-deinstall.sh
# of create-users-groups (create-manifest puts them into the scripts of the package): a file
# without a line of aZsupport.com gets "From <AZBSD_CONFIG_FROM>. Distributed by
# aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com" in the syntax of its comments (the table of that
# script), first or after "#!", "<?php" or the XML declaration; those two scripts the line of
# the FreeBSD ports, whose framework writes them. A port names more files
# (AZBSD_CONFIG_FILES), the syntax of some (AZBSD_CONFIG_SYNTAX, <pattern>:<syntax>)
# and files to leave as they are (AZBSD_CONFIG_SKIP), all relative to PREFIX. The report:
# ${WRKDIR}/azbsd-copyright.txt, a line a file; a file of no known syntax gets no line, is
# printed and fails the test of the packages; a format without comments (JSON) is listed.
AZBSD_CONFIG_FROM?=	${PORTNAME}
.if empty(POST_PLIST:Mazbsd-copyright)
POST_PLIST+=	azbsd-copyright
.endif
.if empty(AZBSD_HASH_FILES:M${AZBSD_OVERLAY}/Mk/azbsd-copyright.sh)
AZBSD_HASH_FILES+=	${AZBSD_OVERLAY}/Mk/azbsd-copyright.sh
.endif
.if !target(azbsd-copyright)
azbsd-copyright:
	@${SETENV} AZBSD_CONFIG_SYNTAX=${AZBSD_CONFIG_SYNTAX:Q} AZBSD_CONFIG_FILES=${AZBSD_CONFIG_FILES:Q} \
		AZBSD_CONFIG_SKIP=${AZBSD_CONFIG_SKIP:Q} TMPDIR=${WRKDIR} \
		${SH} ${AZBSD_OVERLAY}/Mk/azbsd-copyright.sh stage ${STAGEDIR} ${PREFIX} ${TMPPLIST} \
		${AZBSD_CONFIG_FROM:Q} ${WRKDIR} > ${WRKDIR}/azbsd-copyright.txt
	@${SED} -n -E 's/^(unknown|failed) /===>  azbsd-copyright: no line, \1: /p' ${WRKDIR}/azbsd-copyright.txt
.endif

# The compilers of the build named in the files of the package as those of the base system
# (27.11.2026): clang of devel/llvm<N> (above) and GCC of lang/gcc<N> (Mk/Uses/azgcc.mk) are
# build dependencies only, and what a server builds against a package takes the compiler the
# package names (sysconfig of Python, Config of Perl, rbconfig.rb of Ruby, PGXS of
# PostgreSQL, apxs and apr-1-config of Apache and APR, tclConfig.sh, the loadable builtins of
# bash, curl-config, configure.xml of ImageMagick), a server has neither.
# azbsd-cc-names, a target of POST_PLIST (after the install), rewrites with
# Mk/azbsd-cc-names.sh the text files of the stage that name them: cc, c++ and cpp, ar,
# nm, ranlib and ld for clang${LLVM_DEFAULT}, clang++${LLVM_DEFAULT}, clang-cpp${LLVM_DEFAULT}
# and the tools of their LLVM, for gcc<N> (with -static-libgcc), g++<N>, cpp<N> and the gcc-ar,
# gcc-nm and gcc-ranlib of GCC; inside the build the cc of the BINARY_ALIAS above is clang of
# devel/llvm<N> again. Not for the compilers themselves (devel/llvm*, lang/gcc*).
# tools/cc-path-check.sh (tools/build.sh) fails a run with a package that names them still.
.if !(${.CURDIR:H:T} == devel && !empty(.CURDIR:T:Mllvm[0-9]*)) && \
	!(${.CURDIR:H:T} == lang && !empty(.CURDIR:T:Mgcc[0-9]*))
.  if empty(POST_PLIST:Mazbsd-cc-names)
POST_PLIST+=	azbsd-cc-names
.  endif
.endif
.if empty(AZBSD_HASH_FILES:M${AZBSD_OVERLAY}/Mk/azbsd-cc-names.sh)
AZBSD_HASH_FILES+=	${AZBSD_OVERLAY}/Mk/azbsd-cc-names.sh
.endif
.if !target(azbsd-cc-names)
azbsd-cc-names:
	@${SETENV} AZBSD_CLANG=${LLVM_DEFAULT} AZBSD_GCC=${AZBSD_GCC:U:M[0-9]*} LOCALBASE=${LOCALBASE} \
		${SH} ${AZBSD_OVERLAY}/Mk/azbsd-cc-names.sh ${STAGEDIR}
.endif

# The programs and shared libraries of every package stripped (aZ, 13.12.2026 10:33: a port
# that installs its files by its own make install, with no INSTALL_PROGRAM, INSTALL_LIB or
# strip of its own, came out not stripped, and only the debug check of tools/build.sh caught
# it). azbsd-strip, a target of POST_PLIST (after the install and the post-install of the
# port), runs Mk/azbsd-strip.sh on the stage: an ELF program or shared object of x86-64 that
# still has a symbol table or debug information is stripped by STRIP_CMD, as install -s
# does; not the objects, archives and kernel modules, not an ELF of another machine, not
# what AZBSD_STRIP_SKIP of the port names (patterns of sh relative to the stage); none with
# STRIP empty (WITH_DEBUG). Its report: ${WRKDIR}/azbsd-strip.txt; a failed strip stops the
# build. tools/debug-check.sh (tools/build.sh) stays the check of the packages.
.if empty(POST_PLIST:Mazbsd-strip)
POST_PLIST+=	azbsd-strip
.endif
.if empty(AZBSD_HASH_FILES:M${AZBSD_OVERLAY}/Mk/azbsd-strip.sh)
AZBSD_HASH_FILES+=	${AZBSD_OVERLAY}/Mk/azbsd-strip.sh
.endif
.if !target(azbsd-strip)
azbsd-strip:
	@if [ -n "${STRIP}" ] && [ -z "${WITH_DEBUG:Dd}" ]; then \
		${SETENV} AZBSD_STRIP_SKIP=${AZBSD_STRIP_SKIP:Q} STRIP_CMD=${STRIP_CMD:Q} TMPDIR=${WRKDIR} \
			${SH} ${AZBSD_OVERLAY}/Mk/azbsd-strip.sh ${STAGEDIR} > ${WRKDIR}/azbsd-strip.txt; \
		r=$$?; \
		${SED} -n -E 's/^(skipped|failed) /===>  azbsd-strip: \1 /p' ${WRKDIR}/azbsd-strip.txt; \
		${ECHO_MSG} "===>  azbsd-strip: $$(${GREP} -c '^stripped ' ${WRKDIR}/azbsd-strip.txt) files stripped"; \
		exit $$r; \
	fi
.endif
