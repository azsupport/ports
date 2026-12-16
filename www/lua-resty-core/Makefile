# www/lua-resty-core of azsupport/ports in the place of the official one (its Makefile,
# pkg-descr and pkg-plist at the official commit f8c5246e, 0.1.34rc3): 0.1.35rc3, the
# lua-resty-core of OpenResty 1.31.9.1 (22.11.2026), with the lua-nginx-module 0.10.32rc8
# and stream-lua-nginx-module 0.0.20rc4 of www/nginx it checks the versions of (it
# stops nginx-lua with any other), updated by us as the set of the newest release
# of OpenResty, not after the FreeBSD ports (aZ, 04.12.2026 01:27: «я вот думаю что lua*
# порты надо самим обновлять как ффмпег и имеджмегик»; the rule of freebsd/upstream.conf
# of azsupport/php-src). The files of lib/ the same as in 0.1.34rc3.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	lua-resty-core
DISTVERSIONPREFIX=	v
DISTVERSION=	0.1.35rc3
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	www

MAINTAINER=	github@azsupport.com
# This port must be kept in sync with the Lua modules of www/nginx
COMMENT=	New FFI-based Lua API for OpenResty NGINX Lua modules (of azsupport/ports)
WWW=		https://github.com/openresty/lua-resty-core \
		https://github.com/azsupport/ports

LICENSE=	BSD2CLAUSE

RUN_DEPENDS=	lua-resty-lrucache>=0.10:www/lua-resty-lrucache \
		luajit-openresty>=2.1:lang/luajit-openresty

USE_GITHUB=	yes
GH_ACCOUNT=	openresty

NO_ARCH=	yes
NO_BUILD=	yes

LUA_MODSHAREDIR=	${LOCALBASE}/share/lua/5.1

PLIST_SUB=	LUA_MODSHAREDIR=${LUA_MODSHAREDIR}

do-install:
	@${MKDIR} ${STAGEDIR}${LUA_MODSHAREDIR}
	@(cd ${WRKSRC}/lib && ${COPYTREE_SHARE} . ${STAGEDIR}${LUA_MODSHAREDIR} "-name *\.lua")

.include <bsd.port.mk>
