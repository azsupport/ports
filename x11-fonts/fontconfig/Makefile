# x11-fonts/fontconfig of azsupport/ports: the official port (Mk/azbsd-official.mk),
# the shared fontconfig of the packages of this tree (aZ, 26.11.2026 13:42: «да»: a port
# with the official name and place, /usr/local, instead of a copy in the shared tree of
# azbsd), on the expat and freetype2 of the ports of the shared libraries of azbsd in their
# official places, textproc/expat2 and print/freetype2 (aZ, 14.12.2026: the official names
# and places for all of them; until then azbsd/expat and azbsd/freetype2 in /usr/local/azbsd,
# the LIB_DEPENDS of the official Makefile emptied): its LIB_DEPENDS as the official one, and
# with NLS (off: OPTIONS_UNSET of tools/make.conf.in) the libintl of devel/gettext-runtime of
# this tree. The libraries of AZBSD_LIB_REQUIRES are those of the needs line of fontconfig in
# azbsd/azbsd/files/deps.conf (tools/azbsd-lib-ports.sh --check compares them).
#
# The release of the official port, its distinfo and patches: 2.18.4 since the pin of
# 02.12.2026 (f8c5246e24; the take line of fontconfig of deps.conf, 2.18.4 for an access
# out of bounds in FcCharSetMerge, oss-security 18.11.2026, went then: the same release
# file and SHA-256). The static fontconfig of the frozen azbsd/azbsd is the same release.
#
# Its manifest (AZBSD_LIB): ${PREFIX}/share/azbsd/interface/fontconfig.txt with the prefix
# line /usr/local (tools/azbsd-interface.sh make: its headers, shared library, archive and
# .pc file, the SHA-256 of its MESON_ARGS, the libraries it requires), so that the ports that
# link it take its interface into their hash, as for the ports of the other libraries of
# azbsd (tools/build.sh).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	x11-fonts/fontconfig
AZBSD_LIB=		fontconfig
AZBSD_LIB_REQUIRES=	expat freetype2

# The options of the official port, as the builder has them (OPTIONS_UNSET of
# tools/make.conf.in): BITMAPS and HINTING_SLIGHT on (its defaults); DOCS, NLS, TEST,
# HINTING_NONE, HINTING_MEDIUM and HINTING_FULL off. Of them only NLS needs a library,
# libintl (USES=gettext-runtime of the official port: devel/gettext-runtime of this tree),
# a library its manifest then requires; TEST needs bash only to test, DOCS nothing.
NLS_VARS=	_AZBSD_FC_REQUIRES=gettext

PLIST_FILES+=	share/azbsd/interface/fontconfig.txt
_USES_stage+=	710:azbsd-fontconfig-manifest

azbsd-fontconfig-manifest:
	@${MKDIR} ${STAGEDIR}${PREFIX}/share/azbsd/interface
	@${SH} ${.CURDIR:H:H}/tools/azbsd-interface.sh make fontconfig ${DISTVERSION} ${STAGEDIR} ${PREFIX} \
		"${MESON_ARGS}" ${AZBSD_LIB_REQUIRES} ${_AZBSD_FC_REQUIRES} > ${STAGEDIR}${PREFIX}/share/azbsd/interface/fontconfig.txt

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
