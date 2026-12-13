# multimedia/ffmpeg: the FFmpeg of azsupport/ports in the place of the official
# multimedia/ffmpeg (the design: the head of azbsd/azbsd/Makefile), the package ffmpeg
# of tools/build-az.sh of azsupport/php-src: bin/ffmpeg and bin/ffprobe with only
# what the video sites need (files/ffmpeg.conf: why, and the options), its own
# libraries in them.
# tools/ffmpeg-build.sh makes the official port of the pinned commit (its
# distfiles, distinfo and patches; fetched in post-fetch), then applies
# files/ffmpeg/*.patch and builds it with the configure lines of ffmpeg.conf,
# against the shared libraries of azbsd (x264, dav1d, SVT-AV1, libwebp, mozjpeg: a port
# azbsd/<name> each), with the run path /usr/local/azbsd/lib (our ports link each
# other's shared libraries: aZ, 10.11.2026): these at run time too. Built with the AAC encoder libfdk_aac
# (files/ffmpeg-nonfree.conf, --enable-nonfree; AZBSD_FFMPEG_ENV below), one ffmpeg in the
# place of a separate nonfree port (aZ, 16.11.2026: the nonfree part goes when he moves
# to open libraries, within a month); its package is published on his responsibility.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	ffmpeg
DISTVERSION=	9.1
PORTEPOCH=	1
CATEGORIES=	multimedia audio net
# the distfiles are those of the official port (its make fetch in post-fetch)
DISTFILES=

COMMENT?=	FFmpeg for the video sites (ffmpeg, ffprobe)
WWW=		https://ffmpeg.org/ \
		https://github.com/azsupport/ports

# GPL: --enable-gpl, with libx264 (as build-az.sh)
LICENSE=	GPLv2+

# the libraries of azbsd it links, to build and to run (by a file: no ldconfig hints for
# /usr/local/azbsd/lib; their interfaces and those of the libraries they need in its
# hash, tools/build.sh): x264, dav1d, SVT-AV1, libwebp and mozjpeg (the encoder libjpeg);
# cmake: fdk-aac of the nonfree build (tools/ffmpeg-build.sh, b_fdkaac)
BUILD_DEPENDS=	${AZBSD_PREFIX}/lib/libx264.so:azbsd/x264 \
		${AZBSD_PREFIX}/lib/libdav1d.so:azbsd/dav1d \
		${AZBSD_PREFIX}/lib/libSvtAv1Enc.so:azbsd/svtav1 \
		${AZBSD_PREFIX}/lib/libwebp.so:azbsd/webp \
		${AZBSD_PREFIX}/lib/libjpeg.so:azbsd/mozjpeg \
		cmake:devel/cmake-core \
		nasm:devel/nasm
RUN_DEPENDS=	${AZBSD_PREFIX}/lib/libx264.so:azbsd/x264 \
		${AZBSD_PREFIX}/lib/libdav1d.so:azbsd/dav1d \
		${AZBSD_PREFIX}/lib/libSvtAv1Enc.so:azbsd/svtav1 \
		${AZBSD_PREFIX}/lib/libwebp.so:azbsd/webp \
		${AZBSD_PREFIX}/lib/libjpeg.so:azbsd/mozjpeg

USES=		gmake perl5 pkgconfig
USE_PERL5=	build

# the official package in its other flavor has the same files
CONFLICTS_INSTALL=	ffmpeg-nox11

NO_WRKSUBDIR=	yes

# for ffmpeg-build.sh, after AZBSD_ENV: the nonfree build with libfdk_aac (aZ, 16.11.2026)
AZBSD_FFMPEG_ENV=	AZBSD_FFMPEG_NONFREE=yes

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.common"

post-fetch:
	@${SETENV} ${AZBSD_ENV} ${AZBSD_FFMPEG_ENV} AZBSD_FILESDIR=${FILESDIR} ${SH} ${AZBSD_TOOLS}/ffmpeg-build.sh --fetch

do-build:
	@cd ${WRKDIR} && ${SETENV} ${AZBSD_ENV} ${AZBSD_FFMPEG_ENV} AZBSD_FILESDIR=${FILESDIR} ${SH} ${AZBSD_TOOLS}/ffmpeg-build.sh

do-install:
	@${AZBSD_COPY_STAGE}

post-install:
	@${AZBSD_PLIST}

.include <bsd.port.mk>
