# azbsd/azbsd: the static libraries of /usr/local/azbsd/static (the package
# azbsd), and the head of the design of the ports of this tree that build the
# libraries of azbsd and the programs.
#
# DESIGN of the ports that take over the builds of tools/build-az.sh of
# https://github.com/azsupport/php-src (08.11.2026, aZ: the development of
# these packages moves into this tree), every library of the shared tree a port of
# its own since 27.11.2026 (aZ, 26.11.2026: «да», «ну так чего потом уж, делай
# сразу»):
#
#   package       origin                 files
#   azbsd     azbsd/azbsd    /usr/local/azbsd/static: the static tree
#                                        static/{lib,include,bin}, for PHP built on a
#                                        server (tools/azsupport-ports.sh of
#                                        azsupport/php-src), its manifests in
#                                        static/share/azbsd/interface/, its
#                                        licences in static/LICENSES/;
#                                        share/doc/azbsd/VERSIONS (its path and
#                                        first line are those the fork reads)
#   azbsd-<lib>  azbsd/<lib>     a library of the shared tree, one for each lib
#                                        line of the kind shared of files/deps.conf
#                                        (42; tools/azbsd-lib-ports.sh makes them,
#                                        Makefile.lib; brotli, zstd and lz4 are the
#                                        ports archivers/brotli, archivers/zstd and
#                                        archivers/liblz4): its lib/*.so (SONAME, run path
#                                        /usr/local/azbsd/lib, no ldconfig),
#                                        include/, lib/pkgconfig/, *-config scripts,
#                                        LICENSES/<lib>-*, its manifest
#                                        share/azbsd/interface/<lib>.txt,
#                                        share/doc/azbsd-<lib>/VERSIONS
#   azbsd-services  azbsd/services
#                                        the trigger of pkg that names the services
#                                        to restart (share/pkg/triggers/
#                                        azbsd-services.ucl)
#   fontconfig    x11-fonts/fontconfig   the official port as it is (2.18.4), in
#                                        /usr/local, on the
#                                        shared expat and freetype2 of azbsd, with
#                                        its manifest (prefix /usr/local)
#   curl          ftp/curl               bin/curl, lib/libcurl.so.4 (only curl_*
#                                        exported), the libcurl of every package,
#                                        include/curl...
#   ffmpeg        multimedia/ffmpeg      bin/ffmpeg, bin/ffprobe (the libraries of
#                                        FFmpeg in them)
#   ImageMagick6  graphics/ImageMagick6  bin/*6, etc/ImageMagick-6 (our policy),
#                                        share/ImageMagick-6; its shared
#                                        libMagickCore-6.Q16 and libMagickWand-6.Q16
#                                        and lib/ImageMagick-6.* in azbsd/lib
#   ImageMagick7  graphics/ImageMagick7  bin/magick and its links,
#                                        etc/ImageMagick-7 (our policy), ...; its
#                                        shared libMagickCore-7.so and
#                                        libMagickWand-7.so in azbsd/lib, with
#                                        MagickWand-config (imagick links them
#                                        too), and its static libraries in
#                                        azbsd/static
#   GraphicsMagick graphics/GraphicsMagick
#                                        bin/gm, share/GraphicsMagick; its shared
#                                        libGraphicsMagick.so and
#                                        libGraphicsMagickWand.so in azbsd/lib, with
#                                        GraphicsMagick-config (gmagick links them
#                                        too), and its static libraries in
#                                        azbsd/static (lib/GraphicsMagick: the
#                                        configuration they read)
#                                        (added 08.11.2026, aZ: GraphicsMagick
#                                        built as our ImageMagick)
#   mc            misc/mc                bin/mc and its links, etc/mc, libexec/mc,
#                                        share/mc: GLib built static by
#                                        tools/mc-build.sh (only mc links it)
#                                        (added 10.11.2026, aZ)
#
# Our ports link each other's shared libraries (aZ, 10.11.2026): those of the library
# ports (with the run path /usr/local/azbsd/lib), of devel/pcre2 and devel/pcre,
# the libcurl.so.4 of ftp/curl; never a static or bundled copy of a library another of
# our ports has. The static tree is for PHP built on a server only
# (tools/azsupport-ports.sh of azsupport/php-src).
#
# The same packages as build-az.sh (the library package named az on 08.11.2026, azbsd
# since 25.11.2026, aZ: «надо бренд продвигать»): names, origins, epochs, files, comments, descriptions,
# maintainer, licences and the annotations cputype, freebsd_ports and
# built_by. Version: that of the official port at the commit of
# files/deps.conf (or of its take line: ImageMagick 7.1.2-35 is 7.1.2.35, as the
# ports write it) with the revision of the build as PORTREVISION (YYMMDDHH,
# UTC), so that a new build is an upgrade of the official package; azbsd: the
# date of its libraries (YYMMDD; 20261108 until 07.12.2026, when the dates of the
# names and versions of azbsd took a year of two digits: a lower version for pkg,
# so pkg install -f azbsd once on each server; 261213 the first build of the static
# tree alone, above 261108 of the package that had both trees). The revision is
# AZBSD_STAMP, the time of the run, given by the builder, which decides what to
# rebuild by the annotation
# azbsd_hash (Mk/bsd.overlay.mk).
# PREFIX stays /usr/local (the plists name
# azbsd/lib/...): with PREFIX=/usr/local/azbsd the framework would move
# azbsd/lib/pkgconfig/*.pc to libdata/pkgconfig (fixup-lib-pkgconfig).
#
# How (the simplest faithful way): each port runs the tested build script of
# php-src, moved into tools/ of this tree, with its conf and patches in files/
# of the port:
#   azbsd/azbsd    tools/azbsd-build.sh --static (build-deps.sh),
#                          tools/azbsd-curl-sources.sh (curl-sources.sh),
#                          tools/azbsd-check-links.py; files/deps.conf,
#                          files/curl.conf, files/curl-deps.conf, files/curl/,
#                          files/deps/
#   azbsd/<lib>        tools/azbsd-build.sh --lib <lib> (Makefile.lib), with
#                          its lines of the confs and its files of files/ here, which
#                          its Makefile names and its build checks
#   ftp/curl               tools/curl-build.sh (build_curl_program of
#                          build-deps.sh)
#   multimedia/ffmpeg      tools/ffmpeg-build.sh, files/ffmpeg.conf,
#                          files/ffmpeg/*.patch
#   graphics/ImageMagick6  tools/imagemagick-build.sh, one ImageMagick per run;
#   graphics/ImageMagick7  ImageMagick7/files/imagemagick.conf and policy.xml
#                          (one copy for both), the patches in files/ of each
#   graphics/GraphicsMagick
#                          tools/graphicsmagick-build.sh, files/graphicsmagick.conf
#                          (the coders it registers: GraphicsMagick has no policy),
#                          files/delegates.mgk (none)
#   misc/mc                tools/mc-build.sh, files/mc.conf, files/ubsdtar,
#                          files/archives-bsdtar.patch
# A library is still the official port of the pinned commit: its distfiles,
# distinfo and patches (make patch in ${PORTSDIR}/<origin>, with our
# WRKDIRPREFIX), then configured and built by the script with its own options.
# The official tree of the build has to be that commit (PORTSDIR); the scripts
# no longer check out a tree of their own.
#
# Staging. The libraries are built with the paths they have on the servers: their
# builds find each other in /usr/local/azbsd/static and /usr/local/azbsd (their
# .pc files, *-config scripts, run paths and compiled-in paths name them), so the
# script installs into /usr/local/azbsd of the build machine, as build-az.sh did in
# its VM: this port the static tree (every library of the kind static in one build) and
# share/doc/azbsd/VERSIONS, which do-install copies into ${STAGEDIR}; a library
# port its library, against the packages of the libraries of its needs line installed
# there, the files it installed copied into a stage in ${WRKDIR}. The plists are made
# from the stage. So these ports are built as root (NEED_ROOT: poudriere builds them as
# root even with BUILD_AS_NON_ROOT=yes; make package as root), on a machine or in a
# jail of their own: this script does not start while a package or a PHP build has files
# in /usr/local/azbsd, and removes there only what an unfinished build of its own
# left (marked by the file .az-build, which is not packaged); a library port not while
# its library is there. The programs install with DESTDIR into a stage in ${WRKDIR},
# against the installed library ports, and copy it into ${STAGEDIR}: they write nothing
# outside their WRKDIR.
#
# Dependencies on our libraries: on a library port by a file of it, to build and to run
# (${AZBSD_PREFIX}/lib/<library>.so:azbsd/<lib>; Mk/azbsd-libs.mk), never
# LIB_DEPENDS (no ldconfig hints for /usr/local/azbsd/lib); on this port only to
# build against the static tree (a file of ${AZBSD_STATIC}, AZBSD_STATIC_LIBS);
# on pcre2, pcre and curl (in /usr/local/lib) LIB_DEPENDS. The builder folds into the
# hash of a port the interfaces of the libraries it uses (their manifests), not the
# hashes of their ports. Build order: azbsd and the library ports, pcre2, pcre;
# then curl, ffmpeg, ImageMagick6, ImageMagick7, GraphicsMagick (any order); then PHP.
#
# Distfiles: all of them in the fetch phase, so that the build needs no network
# (poudriere has none there; the VM of CI reaches GitHub badly, which is why
# php-src fetched the take files on the runner, tools/take-fetch.sh). The release
# files the scripts take themselves (the take lines of the libraries of the kind
# static; the bundled curl and its libraries of curl.conf and curl-deps.conf) are
# DISTFILES of this port (Makefile.distfiles, made by tools/azbsd-lib-ports.sh), in
# DISTDIR/azbsd under the names the scripts look for, with a distinfo (the SHA-256
# of the confs, the sizes of the distinfo files of this tree); those of a library
# port are its own; the distfiles of the official ports of the libraries are fetched
# by their own make fetch into ${DISTDIR} (post-fetch: azbsd-build.sh --fetch) and
# checked against their own distinfo by their make patch in the build. A file not in
# DISTDIR is still fetched by the script (a build outside the framework).
#
# Tests (tools/*-test.sh of php-src, moved): not part of make package; they
# test the installed packages, with samples made by the official packages
# before ours are installed (the builder runs them, tools/azbsd-test.sh the link
# tests of build-az.sh).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	azbsd
PORTVERSION=	261213
CATEGORIES=	azbsd devel
.include "${.CURDIR}/Makefile.distfiles"

COMMENT=	Static libraries of /usr/local/azbsd/static, for PHP built on a server
WWW=		https://github.com/azsupport/ports

# As build-az.sh: one licence name for the licences of all the libraries
LICENSE=	MULTI
LICENSE_NAME=	The licences of the libraries of /usr/local/azbsd/static
LICENSE_TEXT=	The licences of the libraries are in /usr/local/azbsd/static/LICENSES
LICENSE_PERMS=	dist-mirror dist-sell pkg-mirror pkg-sell auto-accept

# The build tools of tools/azbsd-build.sh --tools (git only checks the commit of
# PORTSDIR, when it is there); libtool for the autoreconf -fi of gd (USES=autoreconf
# brings autoconf and automake, libtoolize only with USES=libtool)
BUILD_DEPENDS=	bison:devel/bison \
		cmake:devel/cmake-core \
		gperf:devel/gperf \
		libtoolize:devel/libtool \
		lzip:archivers/lzip \
		meson:devel/meson \
		msgfmt:devel/gettext-tools \
		nasm:devel/nasm \
		ninja:devel/ninja \
		python3:lang/python3 \
		tclsh8.6:lang/tcl86
# libimagequant of graphics/libimagequant for gd (LIQ: the palette of imagegif() and
# imagetruecolortopalette() of PHP; aZ, 11.11.2026): the one library of a port of
# this tree in the static tree, linked (it links to its archive), to build and to run.
# GPLv3 or later. The OpenSSL of security/openssl (USES=ssl, DEFAULT_VERSIONS ssl=openssl
# of tools/make.conf.in), to build and to run: the static tree has links to its headers
# and to its libssl.so.17 and libcrypto.so.17 (ssl_static of tools/azbsd-build.sh),
# which PHP built against the tree on a server links (aZ, 12.12.2026 23:23: «линкуй весь
# ссл на наш порт openssl, а не на базу»). No GCC: the static builds are of clang (that
# of the port, and the cc of the base system for zstd, lz4 and oniguruma).
LIB_DEPENDS=	libimagequant.so:graphics/libimagequant

USES=		autoreconf:build gmake perl5 pkgconfig ssl
USE_PERL5=	build

# The build installs into AZBSD_PREFIX of the build machine (see the head)
NEED_ROOT=	yes

# Nothing is extracted by the framework: tools/azbsd-curl-sources.sh unpacks the
# bundled curl, the official ports extract their own distfiles (make patch).
NO_WRKSUBDIR=	yes
EXTRACT_ONLY=

.include "${.CURDIR}/Makefile.common"

post-fetch:
	@${SETENV} ${AZBSD_ENV} AZBSD_FILESDIR=${FILESDIR} ${SH} ${AZBSD_TOOLS}/azbsd-build.sh --fetch

do-build:
	@cd ${WRKDIR} && ${SETENV} ${AZBSD_ENV} AZBSD_FILESDIR=${FILESDIR} \
		CURL_DISTFILES=${DISTDIR}/${DIST_SUBDIR} LOCALBASE=${LOCALBASE} OPENSSLBASE=${OPENSSLBASE} \
		${SH} ${AZBSD_TOOLS}/azbsd-build.sh --static

# what the build left in AZBSD_PREFIX: the static tree and VERSIONS (not the mark of the
# build); its programs and shared libraries stripped (no debug in our packages, aZ
# 17.11.2026; the static libraries keep their symbols)
do-install:
	@${MKDIR} ${STAGEDIR}${AZBSD_PREFIX}
	(cd ${AZBSD_PREFIX} && ${TAR} -cf - static share/doc/azbsd) | (cd ${STAGEDIR}${AZBSD_PREFIX} && ${TAR} -xpf -)
	@${SETENV} STRIP_CMD="${STRIP_CMD}" ${SH} ${AZBSD_TOOLS}/strip-elf.sh ${STAGEDIR}${AZBSD_PREFIX}

post-install:
	@${AZBSD_PLIST}

.include <bsd.port.mk>
