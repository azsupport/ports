# devel/boost-libs of azsupport/ports: the official port (Mk/azbsd-official.mk), Boost built in
# this tree so that its static libraries are PIC (WITH_PIE of tools/make.conf.in: the -fPIE -fPIC
# of Mk/Features/pie.mk go to b2 in the cxxflags of the official compiled.mk), for the PIE programs
# that link them (aZ, 13.12.2026 04:55: «да конечно»): gearmand and gearadmin (Boost.Program_options,
# devel/gearmand) and searchd and the other programs of Manticore (Boost.Context and
# Boost.Filesystem, textproc/manticore); the archives of the official package are not PIC, and -pie
# did not link those. The ports of this tree that need it: these two, to build only (the archives
# linked in, their symbols not exported); databases/mariadb1011-server with OQGRAPH, which is off.
# Options: ICU off (Boost.Locale and Boost.Regex on ICU: no port here uses them; devel/icu is the
# library port of ICU of this tree since 14.12.2026, until then the official one, which the
# repository had not; ICONV of the base system), the others the official defaults (ZSTD of
# archivers/zstd of this tree, SFE). The official Makefile includes boost-all/common.mk and
# compiled.mk by ${.CURDIR:H}: devel/boost-all of this tree has the two, which include those of
# the official tree.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	devel/boost-libs
OPTIONS_EXCLUDE=	ICU

# its shared libraries stripped (aZ, 17.11.2026: no debug in our packages): the post-install of
# the official port strips lib/*.so, the links of its do-install (pax), not the files
# libboost_*.so.<version> b2 installed (tools/debug-check.sh of the full check of 13.12.2026:
# 41 ELF files not stripped); tools/strip-elf.sh the ELF files of lib/ that are not stripped
post-stage:
	@${SETENV} STRIP_CMD="${STRIP_CMD}" ${SH} ${.CURDIR:H:H}/tools/strip-elf.sh ${STAGEDIR}${PREFIX}/lib

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
