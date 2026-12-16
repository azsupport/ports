# devel/libfmt of azsupport/ports: the shared library fmt of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	fmt
PORTVERSION=	12.2.1
CATEGORIES=	devel
MASTER_SITES=	https://github.com/fmtlib/fmt/releases/download/12.2.1/:take
PKGNAMEPREFIX=	lib
DISTFILES=	fmt-12.2.1.zip:take

COMMENT=	Formatting library for C++ (of azsupport/ports)
WWW=		https://fmt.dev/ \
		https://github.com/fmtlib/fmt \
		https://github.com/azsupport/ports

LICENSE=	MIT

AZBSD_LIB=		fmt
AZBSD_LIB_PORT=	devel/libfmt
AZBSD_LIB_CONF=	lib fmt devel/libfmt shared; take fmt 12.2.1 https://github.com/fmtlib/fmt/releases/download/12.2.1/fmt-12.2.1.zip 870a49acec5bcdab236aeea834ebd7f0b8548a7d8cea33c996b6873a37f2d50c fmt-12.2.1
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	devel/libfmt

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
