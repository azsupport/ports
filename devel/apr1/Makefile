# devel/apr1 of azsupport/ports: the shared library apr of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	apr
PORTVERSION=	1.7.6.1.6.6
CATEGORIES=	devel

COMMENT=	Apache Portability Library (of azsupport/ports)
WWW=		https://apr.apache.org/ \
		https://github.com/azsupport/ports

# the licence of what this package has: APR and APR-util without Berkeley DB (--without-berkeley-db): the BSD4CLAUSE of the option BDB1 of its port is not in it (LICENSE of devel/apr1: APACHE20 BSD4CLAUSE, dual)
LICENSE=	APACHE20

LIB_DEPENDS=	libexpat.so:textproc/expat2 \
		libiconv.so:converters/libiconv

AZBSD_LIB=		apr
AZBSD_LIB_PORT=	devel/apr1
AZBSD_LIB_CONF=	lib apr devel/apr1 shared; needs apr expat libiconv
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	devel/apr1

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
