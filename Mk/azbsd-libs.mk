# Mk/azbsd-libs.mk: the shared libraries of azbsd a port of this tree links (aZ, 10.11.2026:
# our ports link each other's shared libraries), each seen with its own headers and
# .pc files only: the include directory of azbsd has others (GNU iconv.h, libintl.h ...),
# which a port is not to take by -I of the whole directory. graphics/vips does the same
# by hand. The port names the libraries of azbsd (their names in azbsd/azbsd/files/deps.conf)
# with a shared library of each, before it includes this file:
#
#   AZBSD_LIBS=	freetype2:libfreetype.so fontconfig:libfontconfig.so png:libpng16.so
#   .include "${.CURDIR:H:H}/Mk/azbsd-libs.mk"
#
# This file gives the port:
# - BUILD_DEPENDS and RUN_DEPENDS on that file of the port of each library: azbsd/<name>, in
#   ${AZBSD_PREFIX}; fontconfig is x11-fonts/fontconfig, in ${LOCALBASE}
#   (AZBSD_LIB_ORIGIN.<name> and AZBSD_LIB_PREFIX.<name> below; the builder takes the
#   interfaces of these libraries into the azbsd_hash of the port, tools/build.sh);
# - before do-configure (azbsd-libs-prepare): ${AZBSD_LIBS_DIR} in the work, include/ with
#   links to the headers of these libraries and of those they require (the manifests of the
#   library ports, ${AZBSD_PREFIX}/share/azbsd/interface/<name>.txt: the lines file and link
#   under include/, requires, and prefix, the directory of its files when it is not
#   ${AZBSD_PREFIX}), pkgconfig/ with their .pc files (lib/pkgconfig or libdata/pkgconfig of that
#   directory), whose include directory is that include/ (their libraries stay those of their
#   lib/), and the links among them (libpng.pc to libpng16.pc: meson of graphics/cairo asks for
#   libpng, and without it took the libpng of its subprojects/ into its package, build run
#   44379121576);
# - ${AZBSD_LIBS_PKG_CONFIG_LIBDIR}: that pkgconfig/, then those of the framework (the
#   links of PKGCONFIG_BASE), of /usr/local (the ports of this tree) and of the base
#   system, the PKG_CONFIG_LIBDIR of the port (in its CONFIGURE_ENV and MAKE_ENV here,
#   so the framework does not set its own); -I of that include/ (CPPFLAGS: the
#   libintl.h of azbsd for the GLib of devel/glib20, glib/gi18n.h); -L of azbsd (-lintl of
#   the .pc of GLib) and its run path (its directory has no hints of ldconfig).
#
# Only the ports that include it read this file: a change of it builds them again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_LIBS_DIR=		${WRKDIR}/azbsd-libs
AZBSD_LIBS_PKG_CONFIG_LIBDIR=	${AZBSD_LIBS_DIR}/pkgconfig:${WRKDIR}/.pkgconfig:${LOCALBASE}/libdata/pkgconfig:${LOCALBASE}/share/pkgconfig:/usr/libdata/pkgconfig

# the port of a library and the directory of its files, when they are not azbsd/<name>
# and ${AZBSD_PREFIX}
AZBSD_LIB_ORIGIN.fontconfig=	x11-fonts/fontconfig
AZBSD_LIB_PREFIX.fontconfig=	${LOCALBASE}

.for l in ${AZBSD_LIBS}
BUILD_DEPENDS+=	${AZBSD_LIB_PREFIX.${l:C/:.*//}:U${AZBSD_PREFIX}}/lib/${l:C/^[^:]*://}:${AZBSD_LIB_ORIGIN.${l:C/:.*//}:Uazbsd/${l:C/:.*//}}
RUN_DEPENDS+=	${AZBSD_LIB_PREFIX.${l:C/:.*//}:U${AZBSD_PREFIX}}/lib/${l:C/^[^:]*://}:${AZBSD_LIB_ORIGIN.${l:C/:.*//}:Uazbsd/${l:C/:.*//}}
.endfor
CONFIGURE_ENV+=	PKG_CONFIG_LIBDIR=${AZBSD_LIBS_PKG_CONFIG_LIBDIR}
MAKE_ENV+=	PKG_CONFIG_LIBDIR=${AZBSD_LIBS_PKG_CONFIG_LIBDIR}
CPPFLAGS+=	-I${AZBSD_LIBS_DIR}/include
LDFLAGS+=	-L${AZBSD_PREFIX}/lib -Wl,-rpath,${AZBSD_PREFIX}/lib
_USES_configure+=	310:azbsd-libs-prepare

azbsd-libs-prepare:
	@${RM} -r ${AZBSD_LIBS_DIR}
	@${MKDIR} ${AZBSD_LIBS_DIR}/include ${AZBSD_LIBS_DIR}/pkgconfig
	@i=${AZBSD_PREFIX}/share/azbsd/interface; todo="${AZBSD_LIBS:C/:.*//}"; seen=""; \
	while [ -n "$$(echo $$todo)" ]; do \
		set -- $$todo; n=$$1; shift; todo="$$*"; \
		case " $$seen " in *" $$n "*) continue ;; esac; \
		seen="$$seen $$n"; \
		if [ ! -f $$i/$$n.txt ]; then \
			${ECHO_MSG} "azbsd-libs: no manifest of the library $$n ($$i/$$n.txt): its port is not installed"; exit 1; \
		fi; \
		pre=$$(${AWK} '$$1 == "prefix" { print $$2; exit }' $$i/$$n.txt); pre=$${pre:-${AZBSD_PREFIX}}; \
		todo="$$todo $$(${AWK} '$$1 == "requires" { print $$2 }' $$i/$$n.txt)"; \
		for p in $$(${AWK} '($$1 == "file" || $$1 == "link") && $$2 ~ /^include\// { print $$2 }' $$i/$$n.txt); do \
			${MKDIR} ${AZBSD_LIBS_DIR}/$${p%/*} && ${LN} -sf $$pre/$$p ${AZBSD_LIBS_DIR}/$$p || exit 1; \
		done; \
		for p in $$(${AWK} '$$1 == "file" && $$2 ~ /^(lib|libdata)\/pkgconfig\/.*\.pc$$/ { print $$2 }' $$i/$$n.txt); do \
			${SED} -e 's|^includedir=.*|includedir=${AZBSD_LIBS_DIR}/include|' \
				-e 's|-I\$${prefix}/include|-I${AZBSD_LIBS_DIR}/include|g' \
				-e "s|-I$$pre/include|-I${AZBSD_LIBS_DIR}/include|g" \
				$$pre/$$p > ${AZBSD_LIBS_DIR}/pkgconfig/$${p##*/} || exit 1; \
		done; \
		for p in $$(${AWK} '$$1 == "link" && $$2 ~ /^(lib|libdata)\/pkgconfig\/.*\.pc$$/ { print $$2 "=" $$3 }' $$i/$$n.txt); do \
			t=$${p#*=}; l=$${p%%=*}; \
			${LN} -sf $${t##*/} ${AZBSD_LIBS_DIR}/pkgconfig/$${l##*/} || exit 1; \
		done; \
	done; \
	${ECHO_MSG} "===>  The libraries of azbsd, each with its own headers:$$seen"
