# lang/luajit-openresty of azsupport/ports in the place of the official one (its
# Makefile, pkg-plist, pkg-descr and patches): the LuaJIT 2.1 of OpenResty, the one Lua
# of the servers of aZ (aZ, 15.11.2026: «Мне не надо зоопарк lua версий», «давай
# luajit»): lua-nginx-module runs on it alone, and the lua51-* modules of this tree.
# v2.1-20261107 ahead of the official v2.1-20250826 (aZ, 16.11.2026): 170 commits, the
# fixes of the JIT on x86 and x64 among them (math.floor()/ceil(), the store
# forwarding of s2l), of FFI string buffers and of the parser. Of the official
# patches the PowerPC ones (src/jit/bcsave.lua, src/vm_ppc.dasc) are out: this
# release has them. v2.1-20261117, the LuaJIT of OpenResty 1.31.9.1 (22.11.2026; the
# official 2.1-20261023 at f8c5246e), updated by us with the set of the newest release
# of OpenResty (aZ, 04.12.2026 01:27: «я вот думаю что lua* порты надо самим обновлять
# как ффмпег и имеджмегик»): after v2.1-20261107 the 9 commits of LuaJIT 2.1 of
# freebsd/upstream.conf of azsupport/php-src (the overflow check of FFI array
# initializers, casts of FFI pointers, the nesting level of the ternary operator, the
# paths of #line of DynASM); the patches of files/ apply as they are.
# The version of the package: 2.1.<YYMMDD of the release>, 2.1.261117 (2.1.20261117 until
# 07.12.2026, when the dates of the versions of azbsd took a year of two digits, aZ:
# «делаем, причина - потому что мы сами порты патчим»: a lower version for pkg, so pkg
# install -f luajit-openresty once where it is installed); AZBSD_UPSTREAM_VERSION:
# the release as OpenResty names it, for its tag (GH_TAGNAME) and the tools that compare
# ours with theirs. The distfile takes both in its name (the same file).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	luajit
AZBSD_UPSTREAM_VERSION=	2.1-20261117
PORTVERSION=	2.1.261117
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	lang
PKGNAMESUFFIX=	-openresty

PATCH_SITES=	https://github.com/openresty/luajit2/commit/

MAINTAINER=	github@azsupport.com
COMMENT=	Just-In-Time Compiler for Lua (OpenResty branch, of azsupport/ports)
WWW=		https://github.com/openresty/luajit2 \
		https://github.com/azsupport/ports

LICENSE=	MIT PD
LICENSE_COMB=	multi
LICENSE_FILE=	${WRKSRC}/COPYRIGHT

IGNORE_riscv64=		fails to compile: lj_arch.h:73:2: No support for this architecture (yet)

USES=		cpe gmake

CONFLICTS_INSTALL=	luajit

USE_LDCONFIG=	yes
# CCDEBUG empty: the src/Makefile of OpenResty sets CCDEBUG= -g (that of LuaJIT leaves it
# empty), and the strip of post-install does not reach the static library: its
# lib/libluajit-5.1.a went out with debug information (tools/debug-check.sh on the
# release azsupport-fbsd15-amd64-v3, 18.11.2026); with it empty its install strips as LuaJIT's
# does (TARGET_STRIP)
MAKE_ARGS=	CC=${CC} Q= CCDEBUG=

USE_GITHUB=	yes
GH_ACCOUNT=	openresty
GH_PROJECT=	luajit2
GH_TAGNAME=	v${AZBSD_UPSTREAM_VERSION}

LUAJIT_VERSION=	2.1
# the committer time of the tag (its .relver in the archive), new with each release:
# git log -1 --format=%ct <tag> (check 47249307617, 04.12.2026: the one of v2.1-20261107 left)
LUAJIT_SOVERSION=	2.1.1794898267

PLIST_SUB+=	VERSION=${LUAJIT_VERSION} SOVERSION=${LUAJIT_SOVERSION}

.include <bsd.port.options.mk>

post-install:
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/bin/${PORTNAME}-${LUAJIT_SOVERSION}
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/lib/libluajit-5.1.so.${LUAJIT_SOVERSION}
	${LN} -sf ${PORTNAME}-${LUAJIT_SOVERSION} \
		${STAGEDIR}${PREFIX}/bin/${PORTNAME}
	${INSTALL_MAN} ${WRKSRC}/etc/luajit.1 ${STAGEDIR}${PREFIX}/share/man/man1

.include <bsd.port.mk>
