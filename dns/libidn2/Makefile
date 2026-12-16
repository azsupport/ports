# dns/libidn2 of azsupport/ports: the shared library libidn2 of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf and curl-deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libidn2
PORTVERSION=	2.3.8
CATEGORIES=	dns
MASTER_SITES=	GNU/libidn:bundle
DISTFILES=	libidn2-2.3.8.tar.gz:bundle

COMMENT=	Implementation of IDNA2008 internationalized domain names (of azsupport/ports)
WWW=		https://www.gnu.org/software/libidn/\#libidn2 \
		https://gitlab.com/libidn/libidn2 \
		https://github.com/azsupport/ports

LICENSE=	GPLv3

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

LIB_DEPENDS=	libiconv.so:converters/libiconv

AZBSD_LIB=		libidn2
AZBSD_LIB_PORT=	bundle
AZBSD_LIB_CONF=	lib libidn2 bundle static,shared; needs libidn2 libiconv; libidn2 2.3.8 dns/libidn2 https://gitlab.com/libidn/libidn2.git libidn2-2.3.8.tar.gz f557911bf6171621e1f72ff35f5b1825bb35b52ed45325dcdee931e5d3c0787a https://ftp.gnu.org/gnu/libidn/libidn2-2.3.8.tar.gz
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
