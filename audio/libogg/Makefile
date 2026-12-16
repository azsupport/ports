# audio/libogg of azsupport/ports: the official port as it is (Mk/azbsd-official.mk),
# libogg 1.3.6, which the VirtualBox of emulators/virtualbox72 links (its audio and
# video recording) and audio/libvorbis needs (aZ, 26.11.2026 13:09: «Делаем его
# самодостаточным — лишние зависимости убираем, нужные собираем у нас.»: every run
# dependency of a package of the repository is a package of it). DOCS off
# (tools/make.conf.in). Compiled by GCC 16 (AZBSD_USES=azgcc, Mk/Uses/azgcc.mk: the USES= of
# the official Makefile would drop it), the rule of the choice of the compiler (a C library that
# gcc16 makes clearly faster: docs/compiler-choice/decision.md of azsupport/azsupport; for the ports
# that came after the measurement of 26.11.2026, aZ 08.12.2026 11:06): lib-bench3 (oggpack, the
# packets into pages and back) faster with gcc16 than with clang 23 by 5.6 % (AMD EPYC 7763, ahead
# in 7 of 7 rounds, lib-bench.yml 48046127035), 4.3 % (Intel Xeon 6975P-C, 6 of 7, 48046122546) and
# 5.2 % (AMD EPYC 9V45, 5 of 7, 48043390030). C alone, no sockets.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	audio/libogg
AZBSD_USES=	azgcc

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
