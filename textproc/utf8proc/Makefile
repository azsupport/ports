# textproc/utf8proc of azsupport/ports: the official port (Mk/azbsd-official.mk), utf8proc 2.12.0, the shared
# libutf8proc of devel/mongo-c-driver130, whose libmongoc links it for SASLprep (utf8proc_NFKC of a password of
# SCRAM-SHA-256 with characters outside ASCII) in the place of the copy of utf8proc 2.8.0 it bundles (aZ, 13.12.2026:
# the ports link the libraries of this tree, dynamically). Until 19.12.2026 the builds took the official package of
# FreeBSD for it (the check build-jail.yml 50505859272: "no package of the repository; needed by mongo-c-driver130").
# Its library in ${LOCALBASE}/lib with the hints of ldconfig: no run path.
# The compiler: gcc16 (AZBSD_USES=azgcc, Mk/Uses/azgcc.mk: the USES= of the official Makefile would drop it), by the
# measurement of utf8proc 2.12.0 built by the cc of the base system, clang23 and gcc16 with the flags of the ports and
# the CMake of the port, on what libmongoc asks of it, utf8proc_NFKC (jail.yml 50513407629 and 50513421001 of this
# repository, 19.12.2026; 9 rounds each, under the load of builds): gcc16 faster in both runs on all three by the pairs
# of a round, 48 passwords -17 and -10 % (8 and 9 of 9 rounds), a text of 16 KB -21 and -15 % (8 and 7 of 9), 8 KB of
# decomposed input -18 and -15 % (8 of 9 in both); the cc of the base system within the spread of clang23
# (docs/compiler-choice/decision.md of azsupport/azsupport, the new ports of 19.12.2026).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	textproc/utf8proc
AZBSD_USES=	azgcc

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
