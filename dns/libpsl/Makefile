# dns/libpsl of azsupport/ports: the shared library libpsl of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf and curl-deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libpsl
PORTVERSION=	0.23.3
CATEGORIES=	dns
MASTER_SITES=	https://github.com/rockdaboot/libpsl/releases/download/0.23.3/:bundle \
		https://codeload.github.com/publicsuffix/list/tar.gz/38e0f38?dummy=/:psllist
DISTFILES=	libpsl-0.23.3.tar.lz:bundle \
		publicsuffix-list-20261130-38e0f38_GH0.tar.gz:psllist

COMMENT=	C library to handle the Public Suffix List (of azsupport/ports)
WWW=		https://github.com/rockdaboot/libpsl \
		https://github.com/azsupport/ports

LICENSE=	MIT

AZBSD_LIB=		libpsl
AZBSD_LIB_PORT=	bundle
AZBSD_LIB_CONF=	lib libpsl bundle static,shared; libpsl 0.23.3 dns/libpsl https://github.com/rockdaboot/libpsl libpsl-0.23.3.tar.lz 9e60f70c9806f5e3f36581e9c05e9d817767953da3428c08e0ed9b9ad321d444 https://github.com/rockdaboot/libpsl/releases/download/0.23.3/libpsl-0.23.3.tar.lz; psl-list 20261130 dns/public_suffix_list - publicsuffix-list-20261130-38e0f38_GH0.tar.gz f585763ddc584b66edcbdddb6f87dae207b238385e2abe2c6f79427044d02fc4 https://codeload.github.com/publicsuffix/list/tar.gz/38e0f38
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
