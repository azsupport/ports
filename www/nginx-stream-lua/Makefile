# www/nginx-stream-lua: the stream Lua module of www/nginx of azsupport/ports, a
# package of its own, on LuaJIT (aZ, 15.11.2026: «давай luajit»); the design is in the head
# of www/nginx/Makefile.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

NGINX_AZ_MODULE=	stream-lua
COMMENT=	Stream Lua module (on LuaJIT) for nginx (of azsupport/ports)
# The archives of ndk and stream-lua-nginx-module (the distinfo here, www/nginx/Makefile):
# those of OpenResty 1.31.9.1 (22.11.2026), as those of www/nginx-lua (aZ, 04.12.2026 01:27:
# «я вот думаю что lua* порты надо самим обновлять как ффмпег и имеджмегик»);
# stream-lua-nginx-module with the patch of the official www/nginx-module-lua-stream
# (files/extra-patch-lua-stream-src_ngx__stream__lua__module.c)
NGINX_AZ_GH_TUPLE=	openresty:ngx_devel_kit:v0.3.6:ndk \
			openresty:stream-lua-nginx-module:v0.0.20rc4:luastream
NGINX_AZ_PATCHES=	luastream:extra-patch-lua-stream-src_ngx__stream__lua__module.c
MASTERDIR=	${.CURDIR}/../nginx

.include "${MASTERDIR}/Makefile"
