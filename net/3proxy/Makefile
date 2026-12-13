# net/3proxy of azsupport/ports in the place of the official net/3proxy: 3proxy
# 0.9.9.5 (05.12.2026), the LTS line of upstream (aZ, 11.11.2026), for the fixes of
# its vulnerabilities (RADIUS replies and PTR answers past buffers on the stack, the
# match data of pcre rules shared by connections, StringsPlugin past the lines of
# its string tables ...). The official port has 0.9.5, which upstream no longer
# supports (SECURITY.md: not before 0.9.8). 0.9.9.4 is 0.9.9.3 with the fixes of the
# 0.9 branch this port carried as patches from 0.9.9.3 (1501217: a pcre rule without
# an ACL freed as the match data of a connection; 5aa3886: tlspr past a short
# ServerHello; d82b780: the credentials of an earlier request on a keep-alive
# connection taken for the next; f105a27, 4f4862e, 1772ded, 6b3a0f8 and 4f7a611: a
# host name with a control byte or a space refused where it is read, so it never
# reaches the request line of a parent proxy or a rule, a login of smtpp of a port
# alone names no host, a UDP association whose authorization fails or whose parent of
# the rules does not answer is not relayed direct, the pre-authorization of a UDP
# ASSOCIATE not cached for later requests, a SOCKS4a request not a connect to the null
# address): the same sources but its version files (the release file is the tree of
# its tag). With users with NT passwords without TLS as in 0.9.5
# (files/patch-src_auth.c, files/patch-src_conf.c). 0.9.9.5 fixes: dnspr no longer
# answers a query one byte short of its question with a byte read past it, proxy ends
# a connection at the second empty line before a request (a client sending CRLF alone
# held its slot and had the buffer cleared for each line), ftppr frees the password of
# an earlier PASS (the process grew with every one) and answers 530 to a command before
# the login, the admin page shows an ODBC log target without its user and password,
# resolve asks the next name server after one that fails, radius takes a port with the
# address of its server, tlspr sends the split ClientHello once connected.
#
# Built with CMake, as upstream advises (README.md), with the names and paths of the
# official port: the standalone servers without a prefix (-D3PROXY_BINARY_PREFIX=),
# proxy as httppr, the crypt tool mycrypt (and its manual page), the plugins in
# lib/3proxy (their names end in .ld.so now: links by the names of 0.9.5 for the
# configs that load them, StringsPlugin.so, TrafficPlugin.so and pamauth.so; PCRE is
# inside 3proxy since 0.9.7, and a "plugin ... PCREPlugin.so pcre_plugin" line is
# taken as it is), the sample config with the patch of the official port brought up
# to 0.9.9.3 (the same in 0.9.9.4 and 0.9.9.5), its rc.d script and pkg-descr. More than the
# official port installs, all of them built by upstream: the servers tlspr (by the
# name in the TLS ClientHello) and imapp (0.9.8), FilePlugin and TransparentPlugin.
# PCRE2 the shared library of devel/pcre2 of this tree, PAM (PamAuth) of the base
# system; without TLS (the TLS servers and clients and the MITM inside 3proxy since
# 0.9.7), as the official port: net/3proxy-openssl (PKGNAMESUFFIX -openssl, the same
# files) has it, on the OpenSSL of security/openssl of this tree (aZ, 11.11.2026); no ODBC, no LDAP
# plugin. Not the install of CMake: it puts files in /opt, an rc.d script and a
# config directory of its own. Built with it on Linux: users with CL, CR ($1$, $3$)
# and NT passwords and a pcre rule without an ACL; on a keep-alive connection a
# request without credentials after one with them: 200 without the fix d82b780 (then
# files/patch-src_proxy.c on 0.9.9.3), 407 with it.
# The user and the group 3proxy, uid and gid 548 (aZ, 08.12.2026 17:24: «setuid/setgid
# есть, а монитора нету (пока что) так что давай для прокси свой uid/gid сделаем»; 548 of
# 3proxy in Gentoo, free in the UIDs and GIDs of FreeBSD: ports/research/261208-3proxy-user.md
# of azsupport/azsupport), as textproc/manticore (312): files/UIDs and files/GIDs, and
# pkg-pre-install stopping the installation, before anything is made, when 548 is another's;
# a pkg-message on removal with the commands that remove them. 3proxy runs as root until
# setgid 548 and setuid 548 of its configuration (the sample has them, after the services
# on ports below 1024: files/patch-cfg_3proxy.cfg.sample), and reopens its log after that:
# /var/log/3proxy 3proxy:3proxy 0750. The configuration root:wheel 0600 (aZ, 08.12.2026
# 15:41: «Группу юзера вообще не давать тем кто изначально рутом читает»: 3proxy reads it as
# root at its start, h_setuid and h_setgid of src/conf.c take effect where they stand; it can
# hold passwords); with monitor in it 3proxy reads it again as the user of setuid, which
# needs root:3proxy 0640: the rc script warns by what the configuration has, with the
# commands. pidfile of the configuration, when there is one, is written where it stands (as
# root before setuid); the rc script names none.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	3proxy
DISTVERSION=	0.9.9.5
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	net
MASTER_SITES=	https://github.com/3proxy/3proxy/releases/download/${DISTVERSION}/

MAINTAINER=	github@azsupport.com
COMMENT?=	Proxy servers set (support HTTP(S), FTP, SOCKS, POP3, TCP & UDP) (of azsupport/ports)
WWW=		https://3proxy.org/ \
		https://github.com/azsupport/ports

LICENSE=	APACHE20 BSD3CLAUSE GPLv2+ LGPL21+
LICENSE_COMB=	dual

LIB_DEPENDS=	libpcre2-8.so:devel/pcre2

USES=		cmake cpe pkgconfig
USE_RC_SUBR=	3proxy
USERS=		3proxy
GROUPS=		3proxy
UID_FILES=	${PORTSDIR}/UIDs ${FILESDIR}/UIDs
GID_FILES=	${PORTSDIR}/GIDs ${FILESDIR}/GIDs
SUB_FILES=	pkg-message
SUB_LIST=	3PROXY_LOGDIR=${3PROXY_LOGDIR}

CMAKE_ARGS=	-D3PROXY_BINARY_PREFIX= \
		-D3PROXY_USE_WOLFSSL=OFF \
		-D3PROXY_USE_PCRE2=ON \
		-D3PROXY_USE_PAM=ON \
		-D3PROXY_USE_ODBC=OFF

# TLS only in 3proxy-openssl
.if ${PKGNAMESUFFIX:U} == "-openssl"
CMAKE_ARGS+=	-D3PROXY_USE_OPENSSL=ON \
		-DOPENSSL_ROOT_DIR=${OPENSSLBASE}
USES+=		ssl
CONFLICTS_INSTALL=	3proxy
.else
CMAKE_ARGS+=	-D3PROXY_USE_OPENSSL=OFF
CONFLICTS_INSTALL=	3proxy-openssl
.endif

# PIE (26.11.2026, readelf: 3proxy, mycrypt and the servers EXEC): Mk/Features/pie.mk
# gives a cmake port -DCMAKE_POSITION_INDEPENDENT_CODE alone, and CMake links a program
# with -pie only after check_pie_supported() under the policy CMP0083
# (cmLocalGenerator.cxx); so the flags pie.mk gives the other ports, in the flags of every
# check of cmake (try_compile) too: -fPIE -fPIC and -pie (the driver leaves -pie out with
# -shared); checked by tools/hardening-check.sh after the install
CFLAGS+=	-fPIE -fPIC
CXXFLAGS+=	-fPIE -fPIC
LDFLAGS+=	-pie

PLIST_SUB=	3PROXY_LOGDIR=${3PROXY_LOGDIR} \
		PORTNAME=${PORTNAME}

PORTDOCS=	README.md

OPTIONS_DEFINE=	DOCS

3PROXY_LOGDIR=	/var/log/${PORTNAME}
3PROXY_SERVERS=	ftppr imapp pop3p smtpp socks tcppm tlspr udppm
3PROXY_PLUGINS=	FilePlugin PamAuth StringsPlugin TrafficPlugin TransparentPlugin

post-patch:
	@${REINPLACE_CMD} -e 's|%%3PROXY_LOGDIR%%|${3PROXY_LOGDIR}|' ${WRKSRC}/cfg/3proxy.cfg.sample
	@${REINPLACE_CMD} -E -e 's| proxy( ?\(8\))| httppr\1|' -e 's|3proxy_crypt|mycrypt|g' ${WRKSRC}/man/*
	@${REINPLACE_CMD} -E -e 's|([^P] "?)proxy|\1httppr|' ${WRKSRC}/man/proxy.8
	@${REINPLACE_CMD} -E -e 's|#!/.+|#!${PREFIX}/bin/3proxy|' -e 's|/[^ ]+/3proxy\.cfg|${PREFIX}/etc/3proxy.cfg|' \
		-e 's|3proxy\.cfg \(3\)|3proxy.cfg (5)|' ${WRKSRC}/man/3proxy.8

# its CMake finds PCRE2 and PAM QUIET: a build without them stops here, and
# 3proxy-openssl without libssl
post-build:
	@${READELF} -d ${BUILD_WRKSRC}/bin/3proxy | ${GREP} -q 'libpcre2-8' || \
		{ ${ECHO_MSG} "==> 3proxy was built without PCRE2"; ${FALSE}; }
	@${TEST} -f ${BUILD_WRKSRC}/bin/PamAuth.ld.so || \
		{ ${ECHO_MSG} "==> 3proxy was built without PAM (PamAuth.ld.so)"; ${FALSE}; }
.if ${PKGNAMESUFFIX:U} == "-openssl"
	@${READELF} -d ${BUILD_WRKSRC}/bin/3proxy | ${GREP} -q 'libssl' || \
		{ ${ECHO_MSG} "==> 3proxy-openssl was built without TLS"; ${FALSE}; }
.endif

do-install:
	@${MKDIR} ${STAGEDIR}${3PROXY_LOGDIR} ${STAGEDIR}${PREFIX}/lib/${PORTNAME}
	${INSTALL_PROGRAM} ${BUILD_WRKSRC}/bin/3proxy ${BUILD_WRKSRC}/bin/mycrypt ${STAGEDIR}${PREFIX}/bin/
	${INSTALL_PROGRAM} ${BUILD_WRKSRC}/bin/proxy ${STAGEDIR}${PREFIX}/bin/httppr
.for s in ${3PROXY_SERVERS}
	${INSTALL_PROGRAM} ${BUILD_WRKSRC}/bin/${s} ${STAGEDIR}${PREFIX}/bin/
.endfor
.for p in ${3PROXY_PLUGINS}
	${INSTALL_LIB} ${BUILD_WRKSRC}/bin/${p}.ld.so ${STAGEDIR}${PREFIX}/lib/${PORTNAME}/
.endfor
	${RLN} ${STAGEDIR}${PREFIX}/lib/${PORTNAME}/StringsPlugin.ld.so ${STAGEDIR}${PREFIX}/lib/${PORTNAME}/StringsPlugin.so
	${RLN} ${STAGEDIR}${PREFIX}/lib/${PORTNAME}/TrafficPlugin.ld.so ${STAGEDIR}${PREFIX}/lib/${PORTNAME}/TrafficPlugin.so
	${RLN} ${STAGEDIR}${PREFIX}/lib/${PORTNAME}/PamAuth.ld.so ${STAGEDIR}${PREFIX}/lib/${PORTNAME}/pamauth.so
	${INSTALL_DATA} ${WRKSRC}/cfg/3proxy.cfg.sample ${STAGEDIR}${PREFIX}/etc/
	${INSTALL_MAN} ${WRKSRC}/man/3proxy.cfg.5 ${STAGEDIR}${PREFIX}/share/man/man5/
	${INSTALL_MAN} ${WRKSRC}/man/3proxy.8 ${STAGEDIR}${PREFIX}/share/man/man8/
	${INSTALL_MAN} ${WRKSRC}/man/proxy.8 ${STAGEDIR}${PREFIX}/share/man/man8/httppr.8
	${INSTALL_MAN} ${WRKSRC}/man/3proxy_crypt.8 ${STAGEDIR}${PREFIX}/share/man/man8/mycrypt.8
.for s in ${3PROXY_SERVERS}
	${INSTALL_MAN} ${WRKSRC}/man/${s}.8 ${STAGEDIR}${PREFIX}/share/man/man8/
.endfor

post-install:
	@${SH} ${.CURDIR:H:H}/tools/hardening-check.sh ${STAGEDIR}${PREFIX}/bin ${STAGEDIR}${PREFIX}/lib/${PORTNAME}

do-install-DOCS-on:
	@${MKDIR} ${STAGEDIR}${DOCSDIR}
	cd ${WRKSRC} && ${INSTALL_DATA} ${PORTDOCS} ${STAGEDIR}${DOCSDIR}/

.include <bsd.port.mk>
