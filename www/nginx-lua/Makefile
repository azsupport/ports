# www/nginx-lua: the Lua modules of www/nginx of azsupport/ports, a
# package of its own, on LuaJIT (aZ, 15.11.2026: «давай luajit»); the design is in the head
# of www/nginx/Makefile.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

NGINX_AZ_MODULE=	lua
COMMENT=	Lua module (ndk and lua-nginx-module on LuaJIT) for nginx (of azsupport/ports)
# The archives of ndk and lua-nginx-module (the distinfo here, www/nginx/Makefile): those of
# OpenResty 1.31.9.1 (22.11.2026), the set of its newest release with the lua-resty-core and
# LuaJIT of this tree, updated by us, not after the official www/nginx-module-ndk and -lua
# (0.3.6, 0.10.31 at f8c5246e; aZ, 04.12.2026 01:27: «я вот думаю что lua* порты надо самим
# обновлять как ффмпег и имеджмегик»); lua-nginx-module with the fix of its master for QUIC
# under ssl_*_by_lua* (fc90cf4e0ae7, 24.11.2026, after 0.10.32rc8:
# files/extra-patch-lua-quic-drain)
NGINX_AZ_GH_TUPLE=	openresty:ngx_devel_kit:v0.3.6:ndk \
			openresty:lua-nginx-module:v0.10.32rc8:lua
NGINX_AZ_PATCHES=	lua:extra-patch-lua-quic-drain
MASTERDIR=	${.CURDIR}/../nginx

.include "${MASTERDIR}/Makefile"
