# dns/libpsl of azsupport/ports: the shared library libpsl of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf and curl-deps.conf: do not edit; --write makes it again.
# Unlike the official port, no Public Suffix List built in (aZ, 19.12.2026 18:26: «не надо
# вшивать»): libpsl reads at run time the file of the package public_suffix_list,
# ${LOCALBASE}/share/public_suffix_list/public_suffix_list.dat (PSL_DISTFILE, its
# psl_dist_filename(); s_libpsl of tools/azbsd-build.sh, lib_libpsl of
# azbsd/azbsd/files/curl/build-libcurl.sh), a dependency to run: curl, wget and every
# package on libcurl take a new list with that package, without a new libpsl or curl.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libpsl
PORTVERSION=	0.23.3
CATEGORIES=	dns
MASTER_SITES=	https://github.com/rockdaboot/libpsl/releases/download/0.23.3/:bundle
DISTFILES=	libpsl-0.23.3.tar.lz:bundle

COMMENT=	C library to handle the Public Suffix List (of azsupport/ports)
WWW=		https://github.com/rockdaboot/libpsl \
		https://github.com/azsupport/ports

LICENSE=	MIT

RUN_DEPENDS=	${LOCALBASE}/share/public_suffix_list/public_suffix_list.dat:dns/public_suffix_list

AZBSD_LIB=		libpsl
AZBSD_LIB_PORT=	bundle
AZBSD_LIB_CONF=	lib libpsl bundle static,shared; libpsl 0.23.3 dns/libpsl https://github.com/rockdaboot/libpsl libpsl-0.23.3.tar.lz 9e60f70c9806f5e3f36581e9c05e9d817767953da3428c08e0ed9b9ad321d444 https://github.com/rockdaboot/libpsl/releases/download/0.23.3/libpsl-0.23.3.tar.lz
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
