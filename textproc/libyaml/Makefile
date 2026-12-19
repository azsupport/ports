# textproc/libyaml of azsupport/ports: the shared library libyaml of azbsd under the name of the official
# package, made by tools/azbsd-lib-ports.sh from its lines of
# azbsd/azbsd/files/deps.conf: do not edit; --write makes it again.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	libyaml
PORTVERSION=	0.2.7
CATEGORIES=	textproc

COMMENT=	YAML 1.1 parser and emitter written in C (of azsupport/ports)
WWW=		https://pyyaml.org/wiki/LibYAML \
		https://github.com/azsupport/ports

LICENSE=	MIT

BUILD_DEPENDS=	gcc16:lang/gcc16
AZBSD_LIB_CC=	gcc16

AZBSD_LIB=		libyaml
AZBSD_LIB_PORT=	textproc/libyaml
AZBSD_LIB_CONF=	lib libyaml textproc/libyaml shared
AZBSD_LIB_FILES=
AZBSD_HASH_OFFICIAL=	textproc/libyaml

.include "${.CURDIR:H:H}/azbsd/azbsd/Makefile.lib"
.include <bsd.port.mk>
