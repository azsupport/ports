# security/lua-resty-openssl of azsupport/ports in the place of the official one (its
# Makefile, pkg-descr and pkg-plist at the official commit f8c5246e, 1.9.0): 1.10.1 of
# 08.12.2026, by the release of the upstream, not after the FreeBSD port (aZ, 04.12.2026
# 01:27: «я вот думаю что lua* порты надо самим обновлять как ффмпег и имеджмегик»; the
# rule of freebsd/upstream.conf of azsupport/php-src). 1.10.0: SM2 keys in pkey, the
# SSL accessors of lua-resty-core and OpenResty 1.31.8 in auxiliary/nginx.lua (the code
# before them in the new auxiliary/nginx_legacy.lua), ecdsa and ec; the mTLS of
# resty.http (pkey.new, x509 check_private_key) is in the test of servers. 1.10.1
# (a9a07cc): the cache of the schemas of JWK keyed by type, selection and properties (the
# type alone before: a schema of another selection was reused), a private OKP key of a JWK
# without "d" refused, the properties given to EVP_PKEY_CTX_new_from_name, and the
# extensions of a CSR freed by the GC also when X509V3_add1_i2d failed.
# Based on the FreeBSD ports. Changes: Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	lua-resty-openssl
DISTVERSION=	1.10.1
PORTREVISION=	${AZSUPPORT_STAMP:U0}
CATEGORIES=	security

MAINTAINER=	github@azsupport.com
COMMENT=	FFI-based OpenSSL binding for OpenResty / ngx_lua (of azsupport/ports)
WWW=		https://github.com/fffonion/lua-resty-openssl \
		https://github.com/azsupport/ports

LICENSE=	BSD2CLAUSE

RUN_DEPENDS=	luajit-openresty>=2.1:lang/luajit-openresty

USES=		ssl
USE_GITHUB=	yes
GH_ACCOUNT=	fffonion

NO_ARCH=	yes
NO_BUILD=	yes

LUA_MODSHAREDIR=${LOCALBASE}/share/lua/5.1

PORTDOCS=	README.md

DOCSDIR=	${PREFIX}/share/doc/lua${LUA_VER_STR}/${PORTNAME}

OPTIONS_DEFINE=	DOCS

do-install:
	@${MKDIR} ${STAGEDIR}${LUA_MODSHAREDIR}
	@(cd ${WRKSRC}/lib && ${COPYTREE_SHARE} . ${STAGEDIR}${LUA_MODSHAREDIR} "-name *\.lua")

do-install-DOCS-on:
	@${MKDIR} ${STAGEDIR}${DOCSDIR}
	@${INSTALL_DATA} ${WRKSRC}/README.md ${STAGEDIR}${DOCSDIR}

gen-plist:
	@${FIND} ${WRKSRC}/lib -type f | ${SED} -e 's:${WRKSRC}/lib:share/lua/5.1:g' \
	    | ${SORT} > pkg-plist.new
	@${FIND} ${WRKSRC}/lib/resty/openssl -type d | ${SED} -e 's:${WRKSRC}/lib:@dir share/lua/5.1:g' \
	    | ${SORT} -r >> pkg-plist.new


.include <bsd.port.mk>
