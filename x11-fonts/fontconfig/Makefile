# x11-fonts/fontconfig of azsupport/ports: the official port (Mk/azbsd-official.mk),
# the shared fontconfig of the packages of this tree (aZ, 26.11.2026 13:42: «да»: a port
# with the official name and place, /usr/local, instead of a copy in the shared tree of
# azbsd), on the shared expat and freetype2 of azbsd (azbsd/expat and
# azbsd/freetype2, Mk/azbsd-libs.mk: their headers and .pc files, the run path
# /usr/local/azbsd/lib), not on textproc/expat2 and print/freetype2: its LIB_DEPENDS is
# emptied (a variable of the command line, which the LIB_DEPENDS= of the official
# Makefile does not replace; so is what an option adds there: NLS, below). The libraries
# of AZBSD_LIBS are those of the needs
# line of fontconfig in azbsd/azbsd/files/deps.conf (tools/azbsd-lib-ports.sh
# --check compares them).
#
# The release of the official port, its distinfo and patches: 2.18.4 since the pin of
# 02.12.2026 (f8c5246e24; the take line of fontconfig of deps.conf, 2.18.4 for an access
# out of bounds in FcCharSetMerge, oss-security 18.11.2026, went then: the same release
# file and SHA-256). The static fontconfig of azbsd/azbsd is the same release.
#
# Its manifest (AZBSD_LIB): ${AZBSD_PREFIX}/share/azbsd/interface/fontconfig.txt
# with the prefix line /usr/local (tools/azbsd-interface.sh make: its headers, shared
# library, archive and .pc file, the SHA-256 of its MESON_ARGS, the libraries it requires),
# so that the ports that link it take its interface into their hash, as for the ports of
# the libraries of azbsd (tools/build.sh).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	x11-fonts/fontconfig
AZBSD_LIB=		fontconfig
AZBSD_LIBS=		expat:libexpat.so freetype2:libfreetype.so
.MAKEFLAGS:	LIB_DEPENDS=

# The options of the official port, as the builder has them (OPTIONS_UNSET of
# tools/make.conf.in): BITMAPS and HINTING_SLIGHT on (its defaults); DOCS, NLS, TEST,
# HINTING_NONE, HINTING_MEDIUM and HINTING_FULL off. Of them only NLS needs a library,
# libintl (USES=gettext-runtime: its LIB_DEPENDS, which is emptied here): with NLS on
# that of azbsd/gettext, its headers and .pc files linked as those of AZBSD_LIBS
# (azbsd-libs-prepare); TEST needs bash only to test, DOCS nothing.
NLS_VARS=	AZBSD_LIBS+=gettext:libintl.so
NLS_BUILD_DEPENDS=	${AZBSD_PREFIX}/lib/libintl.so:azbsd/gettext
NLS_RUN_DEPENDS=	${AZBSD_PREFIX}/lib/libintl.so:azbsd/gettext

PLIST_FILES+=	${AZBSD_PREFIX:S,^${PREFIX}/,,}/share/azbsd/interface/fontconfig.txt
_USES_stage+=	710:azbsd-fontconfig-manifest

.include "${.CURDIR:H:H}/Mk/azbsd-libs.mk"

azbsd-fontconfig-manifest:
	@${MKDIR} ${STAGEDIR}${AZBSD_PREFIX}/share/azbsd/interface
	@${SH} ${.CURDIR:H:H}/tools/azbsd-interface.sh make fontconfig ${DISTVERSION} ${STAGEDIR} ${PREFIX} \
		"${MESON_ARGS}" ${AZBSD_LIBS:C/:.*//} > ${STAGEDIR}${AZBSD_PREFIX}/share/azbsd/interface/fontconfig.txt

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
