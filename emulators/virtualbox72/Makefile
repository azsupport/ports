# emulators/virtualbox72 of azsupport/ports (emulators/virtualbox-ose-72 until 07.12.2026: the
# directory with the name of the package, aZ): the official emulators/virtualbox-ose-72
# (Mk/azbsd-official.mk), VirtualBox 7.2 for a server of aZ (20.11.2026), in the flavor
# nox11 only (the package virtualbox72: VBoxManage, VBoxHeadless, VBoxSVC, VBoxBalloonCtrl,
# VBoxAutostart, the rc.d scripts vboxheadless and vboxwatchdog), on the kernel modules
# of emulators/virtualbox72-kmod. The options of aZ: AIO, TPM, UDPTUNNEL and VNC
# on; PYTHON, R0LOGGING, VBOXIMG, VDE and WEBSERVICE off (the official Makefile sets
# OPTIONS_EXCLUDE by its flavor, so these are those of the architecture, amd64, the
# only one of the port); ALSA, DBUS, DEBUG, DOCS, GUESTADDITIONS, NLS, PULSEAUDIO, QT6
# and X11 are those the flavor nox11 leaves out.
#
# libjpeg (mozjpeg), libpng and libxml2 of azbsd (our ports link each other's shared
# libraries: aZ, 10.11.2026), graphics/mozjpeg, graphics/png and textproc/libxml2 of this
# tree under the official names of their packages, as the official port takes them
# (LIB_DEPENDS, USES=jpeg and USE_GNOME=libxml2; aZ, 14.12.2026: until then the shared tree
# /usr/local/azbsd, Mk/azbsd-libs.mk and its run path): LIB_DEPENDS is given on the command
# line of make (.MAKEFLAGS), which the assignments of the official Makefile and of its USES
# do not change, with the other libraries of the official port, each of a port of this
# tree: libcurl of
# ftp/curl; libogg, libvorbis and libvpx (the recording), libtpms (TPM) and libvncserver
# (VNC) of audio/libogg, audio/libvorbis, multimedia/libvpx, sysutils/libtpms and
# net/libvncserver, the official ports as they are (libvncserver on the libpng and
# libjpeg of azbsd, with archivers/lzo2, security/libgcrypt and security/libgpg-error).
# Those five were the official packages of FreeBSD, which the repository does not have,
# until aZ took that back (26.11.2026 13:09: «Делаем его самодостаточным — лишние
# зависимости убираем, нужные собираем у нас.»). The three in LocalConfig.kmk by their
# paths in ${LOCALBASE} (kBuild links a library named by a path as it is), as since
# 20.11.2026, when the official ones in the build (libxml2 of the build tool xsltproc of
# textproc/libxslt) were not to be linked. post-stage checks what they link.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

# The package virtualbox72 (aZ, 21.11.2026: the name with the version, as php84):
# PKGBASE, and PKGNAME on the command line of make (.MAKEFLAGS), as the PKGNAME= of
# bsd.port.mk would replace it; PORTNAME stays virtualbox-ose, so the files are where
# the official port puts them (lib/virtualbox, share/virtualbox-ose); the origin is the
# directory, emulators/virtualbox72. The CONFLICTS_INSTALL of the official port names
# its packages (virtualbox-ose, -legacy, -70, -71, -72 and the -nox11 of each).
PKGBASE=	virtualbox72
.MAKEFLAGS:	PKGNAME=virtualbox72-$${PKGVERSION}

FLAVOR=		nox11
AZBSD_OFFICIAL=	emulators/virtualbox-ose-72
OPTIONS_SLAVE=	AIO TPM UDPTUNNEL VNC
OPTIONS_EXCLUDE_amd64=	PYTHON R0LOGGING VBOXIMG VDE WEBSERVICE
# the rc.d scripts vboxheadless and vboxwatchdog and the message of the official port,
# with the line of aZsupport.com: files/ here (identical but for that line); not its
# vboxinit and vboxwebsrv (WEBSERVICE) nor virtualbox.desktop (QT6), off here; the
# patches stay those of the official port (PATCHDIR)
FILESDIR=	${.CURDIR}/files
.MAKEFLAGS:	LIB_DEPENDS="libcurl.so:ftp/curl libjpeg.so:graphics/mozjpeg libogg.so:audio/libogg \
		libpng.so:graphics/png libvorbis.so:audio/libvorbis libvorbisenc.so:audio/libvorbis \
		libvpx.so:multimedia/libvpx libtpms.so:sysutils/libtpms \
		libvncserver.so:net/libvncserver libxml2.so:textproc/libxml2"

pre-configure:
	@${ECHO_CMD} 'SDK_VBoxLibXml2_INCS := ${LOCALBASE}/include/libxml2' >> ${WRKSRC}/LocalConfig.kmk
	@${ECHO_CMD} 'SDK_VBoxLibXml2_LIBS := ${LOCALBASE}/lib/libxml2.so' >> ${WRKSRC}/LocalConfig.kmk
	@${ECHO_CMD} 'SDK_VBoxLibPng_INCS := ${LOCALBASE}/include/libpng16' >> ${WRKSRC}/LocalConfig.kmk
	@${ECHO_CMD} 'SDK_VBoxLibPng_LIBS := ${LOCALBASE}/lib/libpng16.so' >> ${WRKSRC}/LocalConfig.kmk
	@${ECHO_CMD} 'SDK_VBoxLibJpeg_INCS := ${LOCALBASE}/include' >> ${WRKSRC}/LocalConfig.kmk
	@${ECHO_CMD} 'SDK_VBoxLibJpeg_LIBS := ${LOCALBASE}/lib/libjpeg.so' >> ${WRKSRC}/LocalConfig.kmk

# what the programs and libraries of VirtualBox link (readelf -d): libxml2, libpng16 and
# libjpeg (of azbsd, in /usr/local/lib: no run path of the shared tree /usr/local/azbsd of
# before 14.12.2026), libcurl,
# libvpx, libogg, libvorbis, libtpms and libvncserver, each by some file (none built into
# VirtualBox from its own sources, which its configure does when it finds no library)
post-stage:
	@cd ${STAGEDIR}${PREFIX}/lib/virtualbox || exit 1; \
	need=""; bad=""; \
	for f in $$(${FIND} . -type f \( -name '*.so' -o -perm -u+x \)); do \
		d="$$(/usr/bin/readelf -d "$$f" 2> /dev/null)" || continue; \
		n="$$(printf '%s\n' "$$d" | ${SED} -n 's/.*[Ss]hared library: *\[\(.*\)\].*/\1/p' | ${TR} '\n' ' ')"; \
		need="$$need $$n"; \
		printf '%s\n' "$$d" | ${SED} -n 's/.*[Ll]ibrary r[a-z]*path: *\[\(.*\)\].*/\1/p' | \
			${GREP} -q '/azbsd' && bad="$$bad $${f#./}"; \
	done; \
	miss=""; \
	for l in libxml2 libpng16 libjpeg libcurl libvpx libogg libvorbis libtpms libvncserver; do \
		case " $$need" in *" $$l.so."*) ;; *) miss="$$miss $$l" ;; esac; \
	done; \
	${ECHO_MSG} "===>  The libraries the programs and libraries of VirtualBox link:$$(printf ' %s\n' $$need | ${GREP} -v '^ VBox' | ${SORT} -u | ${TR} -d '\n')"; \
	[ -z "$$miss" ] || ${ECHO_MSG} "===>  linked by no file (built into VirtualBox from its own sources?):$$miss"; \
	[ -z "$$bad" ] || ${ECHO_MSG} "===>  a run path of /usr/local/azbsd:$$bad"; \
	[ -z "$$miss" ] && [ -z "$$bad" ]

# the commands of kBuild in the log (KBUILD_VERBOSE=2; by default kmk prints the name of
# each file alone), so that the check of the flags of tools/build.sh sees the compiler
# lines of VirtualBox too (it said "flags not checked" for this port alone, a quiet
# build); the official do-build gives KMK_FLAGS to kmk, its own -j added after these
KMK_FLAGS+=	KBUILD_VERBOSE=2

# 7.2.24 before the pin: the version and distinfo of the official port at b91962fbd5 (2026-12-18); a pin at or after that
# commit brings them by itself, then these lines go
.MAKEFLAGS:	DISTVERSION=7.2.24
DISTINFO_FILE=	${.CURDIR}/distinfo
.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"

# the kernel modules of this tree, emulators/virtualbox72-kmod: the official Makefile names
# emulators/virtualbox-ose-kmod-72 (RUN_DEPENDS), an origin this tree has no more, so it
# would be the official package; after the framework, which reads RUN_DEPENDS when it is
# used (make -V, the targets of the dependencies and of the package)
RUN_DEPENDS:=	${RUN_DEPENDS:S|:emulators/virtualbox-ose-kmod-72$|:emulators/virtualbox72-kmod|}
