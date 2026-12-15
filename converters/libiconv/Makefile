# converters/libiconv of azsupport/ports: the shared library libiconv of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libiconv
PORTVERSION=	1.19.1
CATEGORIES=	converters devel
MASTER_SITES=	GNU/libiconv:take \
		https://ftpmirror.gnu.org/libiconv/:take
DISTFILES=	libiconv-1.19.1.tar.gz:take

COMMENT=	Character set conversion library (of azsupport/ports)
WWW=		https://www.gnu.org/software/libiconv/ \
		https://github.com/azsupport/ports

LICENSE=	GPLv3

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		libiconv
AZBSD_LIB_PORT=	converters/libiconv
AZBSD_LIB_CONF=	lib libiconv converters/libiconv static,shared; take libiconv 1.19.1 https://ftp.gnu.org/gnu/libiconv/libiconv-1.19.1.tar.gz,https://ftpmirror.gnu.org/libiconv/libiconv-1.19.1.tar.gz 9a06844846d664d7122161700c10a64480d7c7bcead3091925a785b38c91edab libiconv-1.19.1
AZBSD_LIB_FILES=	deps/libiconv-1.19.1
AZBSD_HASH_OFFICIAL=	converters/libiconv

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
