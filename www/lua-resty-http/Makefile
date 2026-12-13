# www/lua-resty-http of azsupport/ports in the place of the official one (its Makefile,
# distinfo and pkg-descr): the HTTP client of OpenResty on the cosockets of nginx, for
# the resize.lua of aZ in the place of socket.http (aZ, 15.11.2026: «да, сделай порт»),
# with the run dependency on www/lua-resty-string the official port misses: its
# resty/http_connect.lua takes to_hex of resty.string when it loads, and
# require "resty.http" fails without it (servers-test.sh, run 43768809488 of
# 15.11.2026). Without lua-resty-openssl, which only the mTLS of resty.http takes and
# the scripts of aZ do not use. resty.http said so at the warn level, with a
# traceback, each time nginx loaded it: at every start, reload and nginx -t (aZ,
# 03.12.2026: «ну оно же дичь спамит»); the notice is at the debug level now
# (files/patch-lib_resty_http__connect.lua), which our nginx does not log, and a
# connect with a client certificate still returns the error of the missing module.
# With it: www/lua-resty-http-openssl, this port (its MASTERDIR) with the run
# dependency on security/lua-resty-openssl, for the mTLS (aZ, 03.12.2026: «на всякий
# случай»); one of the two installs. Its mTLS counted the certificates of the client
# chain with #, which for a table of lua-resty-openssl takes __len only in a LuaJIT
# built with LUAJIT_ENABLE_LUA52COMPAT (the README of lua-resty-openssl; OpenResty
# builds it so, our lang/luajit-openresty not): # was 0, and every connect with a client
# certificate failed «no cert in ssl_client_cert» (test servers of the publications
# 47224160981 and 47224164221, 04.12.2026); count() of lua-resty-openssl instead, in
# the same patch (master of lua-resty-http still has #). 0.18.0 of 06.07.2026, by the
# release of the upstream, not after the official port (0.17.2 at f8c5246e; aZ,
# 04.12.2026 01:27: «я вот думаю что lua* порты надо самим обновлять как ффмпег и
# имеджмегик»): a POST, PUT or PATCH with a body of nil is an error now («Request body
# is nil but POST method expects a body»; 0.17.2 sent Content-Length: 0; the GET of
# resize.lua of aZ is not one), the traceparent header of the request of the client goes
# into the requests of resty.http in the phases with ngx.var (W3C trace context), the
# pool name is logged at the debug level only with pool_debug, the Connection header of
# the answer read without pcall.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	lua-resty-http
DISTVERSIONPREFIX=v
DISTVERSION=	0.18.0
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	www

MAINTAINER=	github@azsupport.com
COMMENT=	Lua HTTP client cosocket driver for OpenResty / ngx_lua (of azsupport/ports)
WWW=		https://github.com/ledgetech/lua-resty-http \
		https://github.com/azsupport/ports

LICENSE=	BSD2CLAUSE
LICENSE_FILE=	${WRKSRC}/LICENSE

RUN_DEPENDS=	luajit-openresty>=2.1:lang/luajit-openresty \
		lua-resty-string>0:www/lua-resty-string

.if ${PKGNAMESUFFIX:U} == "-openssl"
RUN_DEPENDS+=	lua-resty-openssl>0:security/lua-resty-openssl
CONFLICTS_INSTALL=	lua-resty-http
.else
CONFLICTS_INSTALL=	lua-resty-http-openssl
.endif

USE_GITHUB=	yes
GH_ACCOUNT=	ledgetech

NO_ARCH=	yes
NO_BUILD=	yes

LUA_MODSHAREDIR=${LOCALBASE}/share/lua/5.1

PLIST_FILES+=	${LUA_MODSHAREDIR}/resty/http.lua \
		${LUA_MODSHAREDIR}/resty/http_connect.lua \
		${LUA_MODSHAREDIR}/resty/http_headers.lua

PORTDOCS=	README.md

DOCSDIR=	${PREFIX}/share/doc/lua${LUA_VER_STR}/${PORTNAME}

OPTIONS_DEFINE=	DOCS

do-install:
	@${MKDIR} ${STAGEDIR}${LUA_MODSHAREDIR}
	@(cd ${WRKSRC}/lib && ${COPYTREE_SHARE} . ${STAGEDIR}${LUA_MODSHAREDIR} "-name *\.lua")

do-install-DOCS-on:
	@${MKDIR} ${STAGEDIR}${DOCSDIR}
	@${INSTALL_DATA} ${WRKSRC}/README.md ${STAGEDIR}${DOCSDIR}

.include <bsd.port.mk>
