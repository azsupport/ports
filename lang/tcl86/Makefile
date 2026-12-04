# lang/tcl86 of azsupport/ports: the official port (Mk/azsupport-official.mk), Tcl 8.6.18,
# the last release of Tcl 8.6 (aZ, 02.12.2026: an old application of his is to run on the
# last Tcl 8.6, and what in this tree needs tcl86 takes this one, not the official package:
# the code generators of SQLite in azsupport/azsupport, the tests of databases/redis82,
# lang/tcl86-tbcload). In the place of lang/tcl84 (Tcl 8.4.20, 19.11.2026 to 02.12.2026).
# Its official options: TCLMAN, TZDATA and THREADS on, DEBUG off; without DTRACE, as every
# build of this tree (OPTIONS_UNSET of tools/make.conf.in). As the official port, without
# the packages its tarball bundles (itcl, sqlite3, tdbc, thread: its patch of
# unix/Makefile.in).
# The C compiled by GCC 16 of the ports (Mk/Uses/azgcc.mk; a build dependency only; the USES
# of the official Makefile get it by AZSUPPORT_USES of Mk/bsd.overlay.mk): prog-bench of
# 02.12.2026 (array, expr, list, regexp, string) against the base clang 19, run 46926330936:
# GCC 16 -4.9%, clang 23 -1.9% by the median, GCC 16 ahead of clang 23 by 3.2%, clear in 4
# of the 5 (all 5 rounds: regexp, string, list, array); expr within the spread. Its shared
# library is linked by ${CC} ${CFLAGS} ${LDFLAGS} -shared ... ${LDFLAGS} (MAKE_LIB of its
# tcl.m4): the -pie of the LDFLAGS once more after -shared, a program for GCC (Scrt1.o:
# undefined reference to main, the build of 02.12.2026); the gcc16 of Mk/Uses/azgcc.mk leaves it
# out there, tclsh8.6 stays a PIE. tclConfig.sh names cc (Mk/azsupport-cc-names.sh).
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZSUPPORT_OFFICIAL=	lang/tcl86
AZSUPPORT_USES=		azgcc

.include "${.CURDIR:H:H}/Mk/azsupport-official.mk"
