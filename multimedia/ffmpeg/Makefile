# multimedia/ffmpeg: the FFmpeg of azsupport/ports in the place of the official
# multimedia/ffmpeg (azbsd/azbsd/Makefile.common), the package ffmpeg
# of tools/build-az.sh of azsupport/php-src: bin/ffmpeg and bin/ffprobe with only
# what the video sites need (files/ffmpeg.conf: why, and the options), its own
# libraries in them.
# tools/ffmpeg-build.sh makes the official port of the pinned commit (its
# distfiles, distinfo and patches; fetched in post-fetch), then applies
# files/ffmpeg/*.patch and builds it with the configure lines of ffmpeg.conf,
# against the shared libraries of azbsd (x264, dav1d, SVT-AV1, libwebp, mozjpeg: their
# library ports, in /usr/local/lib by the hints of ldconfig; our ports link each
# other's shared libraries: aZ, 10.11.2026): these at run time too. Built with the AAC encoder libfdk_aac
# (files/ffmpeg-nonfree.conf, --enable-nonfree; AZBSD_FFMPEG_ENV below), one ffmpeg in the
# place of a separate nonfree port (aZ, 16.11.2026: the nonfree part goes when he moves
# to open libraries, within a month); its package is published on his responsibility.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	ffmpeg
DISTVERSION=	9.1
PORTEPOCH=	1
CATEGORIES=	multimedia audio net
# the release of the take line of files/ffmpeg.conf (before the port's), a distfile of this
# port (in DISTDIR/azbsd: DIST_SUBDIR of Makefile.common), so that the framework fetches it on
# every build host, checks it against distinfo (the SHA-256 of the line) and keeps it in the
# distfiles, and tools/ffmpeg-build.sh takes it from there (AZBSD_TAKE_DISTFILES); until
# 15.12.2026 the script fetched it into its work directory at each build (the same file of
# multimedia/qt-faststart is in DISTDIR itself, where the script does not look). With it the
# headers of the NVIDIA codecs of tools/ubuntu/sources.conf (nvcodec), which only the FFmpeg of
# tools/ubuntu/build.sh builds (tools/ubuntu/ffmpeg-nvidia.conf): kept on the build hosts as its
# other sources are. None is extracted (EXTRACT_ONLY). Without a take line: the distfiles of the
# official port (its make fetch in post-fetch)
MASTER_SITES=	https://ffmpeg.org/releases/:take \
		https://github.com/FFmpeg/nv-codec-headers/releases/download/n12.1.14.1/:nvcodec
DISTFILES=	${PORTNAME}-${DISTVERSION}.tar.xz:take \
		nv-codec-headers-12.1.14.1.tar.gz:nvcodec

COMMENT?=	FFmpeg for the video sites (ffmpeg, ffprobe)
WWW=		https://ffmpeg.org/ \
		https://github.com/azsupport/ports

# GPL: --enable-gpl, with libx264 (as build-az.sh)
LICENSE=	GPLv2+

# the libraries of azbsd it links, those of the library ports (their interfaces and those
# of the libraries they need in its hash, tools/build.sh): x264, dav1d, SVT-AV1, libwebp and
# mozjpeg (the encoder libjpeg); cmake: fdk-aac of the nonfree build (tools/ffmpeg-build.sh,
# b_fdkaac)
BUILD_DEPENDS=	cmake:devel/cmake-core \
		nasm:devel/nasm
LIB_DEPENDS=	libSvtAv1Enc.so:multimedia/svt-av1 \
		libdav1d.so:multimedia/dav1d \
		libjpeg.so:graphics/mozjpeg \
		libwebp.so:graphics/webp \
		libx264.so:multimedia/libx264

USES=		gmake perl5 pkgconfig
USE_PERL5=	build

# the official package in its other flavor has the same files
CONFLICTS_INSTALL=	ffmpeg-nox11

NO_WRKSUBDIR=	yes
EXTRACT_ONLY=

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
