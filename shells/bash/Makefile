# shells/bash of azsupport/ports: the official port (Mk/azsupport-official.mk) without
# NLS (translations: gettext), on the GNU readline of azsupport (aZ 20.11.2026 19:59: «зачем ты
# встраивал readline если у нас есть эта библиотка в az?»; 12.12.2026 23:54: «делаем»):
# libreadline.so and libhistory.so 8.3.6 of the port azsupport/readline, with the run path
# /usr/local/azsupport/lib (--with-installed-readline: bash 5.3 takes readline 8.3), not
# the copy of readline in bash, which the official port builds into it (statically) unless
# its option PORTS_READLINE, which takes the package of devel/readline (on here, with the
# readline of azsupport in its place, below). The fix of the prompt of
# readline in a single-byte locale (C) after a line that wrapped (Gentoo), which bash
# carried on its copy, is in that readline (azsupport/azsupport/files/deps/readline-8.3.6.patch,
# the same hunk), so not here any more. With three fixes the official port lacks
# (12.11.2026; each file of files/ says what and where from).
# The C compiled by GCC 16 of the ports (Mk/Uses/azgcc.mk; a build dependency only; the
# USES of the official Makefile get it by AZSUPPORT_USES of Mk/bsd.overlay.mk), aZ
# 27.11.2026 08:43 («окей, следуем инфе с тестов»): prog-bench (arith, array, case, func,
# read, string) against the base clang 19, run 45926215732: GCC 16 -6.3%, clang 23 -1.4% by
# the median, GCC 16 faster than clang 23 by 5.1%, clear in 4 of 6 (array, case, func, read
# 5-6%); faster than clang 23 on three other machines too (45905132701, 45913465743,
# 45918232254). The loadable builtins (lib/bash) without the -pie of the LDFLAGS of the
# framework in their SHOBJ_LDFLAGS (post-configure): GCC takes a -pie after -shared for a
# program and links a shared object as one (Scrt1.o: undefined reference to main; clang
# leaves -pie out with -shared); bash itself stays a PIE. Makefile.inc, bash.pc and bashbug
# name cc (Mk/azsupport-cc-names.sh).
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZSUPPORT_OFFICIAL=	shells/bash
OPTIONS_EXCLUDE=	NLS
AZSUPPORT_USES=		azgcc
# the saved status of an ended background job kept when a foreground child gets its
# pid, and the exported environment made once for a command substitution (both from
# the devel branch of bash, as Gentoo carries them on 5.3.20); a byte 0x80-0xFF in
# ${...} read before the table of legal_variable_starter() of bash53-019 (the
# workaround of bug-bash, as openSUSE carries it)
EXTRA_PATCHES=	${.CURDIR}/files/patch-jobs.c-bgp_delete \
		${.CURDIR}/files/patch-execute_cmd.c-comsub-env \
		${.CURDIR}/files/patch-general.h-unsigned-char
# the readline of azsupport: its headers and libraries alone in ${WRKDIR}/rl (the include
# directory of azsupport has others, GNU iconv.h among them), its run path; to build and
# to run by a file (no ldconfig hints for /usr/local/azsupport/lib)
BUILD_DEPENDS+=	${AZSUPPORT_PREFIX}/lib/libreadline.so:azsupport/readline
RUN_DEPENDS+=	${AZSUPPORT_PREFIX}/lib/libreadline.so:azsupport/readline
# the option PORTS_READLINE on, whose helper gives --with-installed-readline, here with the
# directory of the readline of azsupport, and without its dependencies on devel/readline
# (BUILD_DEPENDS, USES=readline): variables of the command line, which the official Makefile
# does not replace (an option off or excluded gets --without-installed-readline from the
# helpers of bsd.options.mk, after any of ours, and configure takes the last one)
shells_bash_SET+=	PORTS_READLINE
.MAKEFLAGS:	PORTS_READLINE_BUILD_DEPENDS= PORTS_READLINE_USES= PORTS_READLINE_CONFIGURE_WITH=installed-readline=$${WRKDIR}/rl
LDFLAGS+=	-Wl,-rpath,${AZSUPPORT_PREFIX}/lib

pre-configure:
	@${MKDIR} ${WRKDIR}/rl/include ${WRKDIR}/rl/lib
	@${LN} -sf ${AZSUPPORT_PREFIX}/include/readline ${WRKDIR}/rl/include/readline
	@${LN} -sf ${AZSUPPORT_PREFIX}/lib/libreadline.so ${AZSUPPORT_PREFIX}/lib/libhistory.so \
		${WRKDIR}/rl/lib/

post-configure:
	@${REINPLACE_CMD} -E -e '/^SHOBJ_LDFLAGS[[:space:]]*=/s/[[:space:]]-pie([[:space:]]|$$)/\1/' \
		${WRKSRC}/examples/loadables/Makefile ${WRKSRC}/examples/loadables/Makefile.inc
	@if ${GREP} -E -n '^SHOBJ_LDFLAGS.*[[:space:]]-pie([[:space:]]|$$)' ${WRKSRC}/examples/loadables/Makefile \
		${WRKSRC}/examples/loadables/Makefile.inc; then ${ECHO_MSG} "-pie in SHOBJ_LDFLAGS still (above)"; ${FALSE}; fi

.include "${.CURDIR:H:H}/Mk/azsupport-official.mk"

