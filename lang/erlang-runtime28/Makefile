# lang/erlang-runtime28 of azsupport/ports in the place of the official one (its Makefile
# at freebsd-ports e700b9a6ca, distinfo, pkg-descr and files/): the Erlang/OTP 28 runtime
# of net/rabbitmq (aZ, 20.11.2026), with KQUEUE, OPENSSL (the crypto of the base system,
# which RabbitMQ needs) and SHARING of the official default; CHUNKS (the documentation in
# the console), CORBA and SCTP off, DTRACE off (tools/make.conf.in), JAVA, ODBC and WX off
# as in the official default. 28.5.0.10 ahead of the pin of tools/build.sh, which has
# 28.5.0.9: a security release of the line we have (the rule of aZ of 04.11.2026), that of
# the official port (e700b9a6ca and 52ff717403, 09.12.2026: the version and CPE_PRODUCT
# with its slash escaped; vuxml 0ab82a9386): CVE-2026-128875 (the packet parsing of
# inet_drv TCP sockets: a peer could crash the VM or, for a server that sends back parts
# of what it got, run code), CVE-2026-133565 (erlang:decode_packet/3 with packet type 4
# and sizes near UINT_MAX: VM memory exposed, memory exhausted or a crash; gen_tcp and ssl
# sockets too), CVE-2026-125415 (binary matches of the x86-64 JIT that should fail),
# CVE-2026-133560 (the destructive update pass of the compiler, off by default now),
# CVE-2026-116963 (an SFTP server with the root option followed links out of the root),
# CVE-2026-129343 (public_key: the name constraints of a chain not intersected, also in
# ssl), CVE-2026-130425 (the signature algorithm of a certificate, CRL or OCSP response
# not checked against the key of the signer: ML-DSA, SLH-DSA and EdDSA in TLS 1.3),
# CVE-2026-123639 (an unordered chain with extra certificates kept a TLS or DTLS handshake
# busy for minutes). The patches, pkg-descr and the message those of the pin. Back to the
# official port (Mk/azbsd-official.mk) when the pin has e700b9a6ca.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	erlang
DISTVERSIONPREFIX=	OTP-
DISTVERSION=	28.5.0.10
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	lang parallel java
PKGNAMESUFFIX=	-runtime${PORTVERSION:C/\..*//}
DIST_SUBDIR=	erlang

MAINTAINER=	github@azsupport.com
COMMENT=	Functional programming language from Ericsson (of azsupport/ports)
WWW=		https://www.erlang.org/

LICENSE=	APACHE20

USES=		compiler cpe gmake ncurses perl5
CPE_VENDOR=	erlang
CPE_PRODUCT=	erlang\/otp
USE_GITHUB=	nodefault
GH_ACCOUNT=	erlang:otp,corba
GH_PROJECT=	otp:otp corba:corba
GH_TAGNAME=	5.2.2:corba
USE_PERL5=	build

GNU_CONFIGURE=	yes
CONFIGURE_ARGS=	--enable-deterministic-build \
		--enable-dirty-schedulers \
		--enable-kernel-poll \
		--enable-smp-support \
		--enable-threads

_ERLANG_LIB=	${PORTNAME}${PORTVERSION:C/\..*//}

DATADIR=	${PREFIX}/share/${PORTNAME}${PKGNAMESUFFIX}
SUB_FILES=	pkg-message
SUB_LIST=	_ERLANG_LIB=${_ERLANG_LIB}

WRKSRC=		${WRKSRC_otp}

OPTIONS_DEFINE=		CHUNKS CORBA DTRACE JAVA KQUEUE ODBC OPENSSL SCTP \
			SHARING WX
OPTIONS_DEFAULT=	CHUNKS CORBA DTRACE KQUEUE OPENSSL SCTP SHARING
# ours: no documentation in the console, no CORBA, no SCTP (aZ, 20.11.2026)
OPTIONS_EXCLUDE=	CHUNKS CORBA SCTP

.if !exists(/usr/sbin/dtrace)
OPTIONS_EXCLUDE+=	DTRACE
.endif

OPTIONS_EXCLUDE_DragonFly=	SCTP
# ld(1) fails to link probes: missing __dtrace_erlang___* symbols
# see also https://reviews.freebsd.org/D22360
OPTIONS_EXCLUDE_aarch64=	DTRACE
OPTIONS_EXCLUDE_armv6=	DTRACE
OPTIONS_EXCLUDE_armv7=	DTRACE
OPTIONS_EXCLUDE_i386=	DTRACE
OPTIONS_EXCLUDE_riscv64=	DTRACE

CHUNKS_DESC=	Enable in-line documentation in Erlang console
CORBA_DESC=	Enable Corba support
KQUEUE_DESC=	Enable Kernel Poll (kqueue) support
SCTP_DESC=	Enable SCTP support
SHARING_DESC=	Enable term copy-and-share support
WX_DESC=	Enable WX application

# If you run Erlang and get a message resembling "WARNING: number of
# probes fixed does not match the number of defined probes (54 != 132,
# respectively)" you probably misconfigured DTrace in some way.

DTRACE_CONFIGURE_WITH=		dynamic-trace=dtrace
DTRACE_CFLAGS=			-fno-omit-frame-pointer
DTRACE_VARS=			STRIP=""
JAVA_USES=			java
JAVA_CONFIGURE_WITH=		javac
JAVA_CONFIGURE_ENV=		ac_cv_prog_JAVAC="${JAVAC}"
KQUEUE_CONFIGURE_ENABLE=	kernel-poll
ODBC_LIB_DEPENDS=		libodbc.so:databases/unixODBC
ODBC_USES=			localbase:ldflags
ODBC_CONFIGURE_WITH=		odbc
OPENSSL_USES=			ssl
OPENSSL_CONFIGURE_WITH=		ssl=${OPENSSLBASE}
SCTP_CONFIGURE_ENABLE=		sctp
SHARING_CONFIGURE_ENABLE=	sharing-preserving
WX_USES=			gl
WX_CONFIGURE_WITH=		wx-config=${WX_CONFIG}
WX_VARS=			USE_GL="gl glu" \
				USE_WX=3.2+ \
				WX_COMPS="wx"

.include <bsd.port.pre.mk>

.if ${COMPILER_TYPE} == clang && ${COMPILER_VERSION} >= 130
# PR 258494
CONFIGURE_ARGS+=	--disable-pgo
.endif

.if ${OPSYS} == FreeBSD
CFLAGS+=	-DMAP_NORESERVE=0
.endif

.if ${ARCH} == i386
MAKE_ARGS+=		ARCH=x86
CONFIGURE_ARGS+=	--disable-year2038
.endif

.if ${ARCH} == armv6 || ${ARCH} == armv7
MAKE_ARGS+=	ARCH=arm
.endif

pre-configure-WX-off:
	echo "disabled by port options" > ${WRKSRC}/lib/debugger/SKIP
	echo "disabled by port options" > ${WRKSRC}/lib/et/SKIP
	echo "disabled by port options" > ${WRKSRC}/lib/observer/SKIP
	echo "disabled by port options" > ${WRKSRC}/lib/wx/SKIP

post-configure-ODBC-on:
	${RM} ${WRKSRC}/lib/odbc/SKIP

post-configure-ODBC-off:
	echo "disabled by port options" > ${WRKSRC}/lib/odbc/SKIP

post-install-CHUNKS-on:
	cd ${WRKSRC_otp} && \
		${SETENV} ERL_TOP=${WRKSRC_otp} \
		${MAKE_CMD} release_docs DOC_TARGETS=chunks \
		RELEASE_ROOT=${STAGEDIR}${PREFIX}/lib/${_ERLANG_LIB}

post-build-CORBA-on:
	cd ${WRKSRC_corba} && \
		${SETENV} OVERRIDE_TARGET=${CONFIGURE_TARGET} ERL_TOP=${WRKSRC_otp} \
		${MAKE_CMD}

post-install-CORBA-on:
	cd ${WRKSRC_corba} && \
		${SETENV} OVERRIDE_TARGET=${CONFIGURE_TARGET} ERL_TOP=${WRKSRC_otp} \
		${MAKE_CMD} release RELEASE_ROOT=${STAGEDIR}${PREFIX}/lib/${_ERLANG_LIB}

post-install-DTRACE-on:
	${MKDIR} ${STAGEDIR}${DATADIR}/dtrace
	${INSTALL_DATA} ${WRKSRC}/erts/emulator/beam/*.d \
		${WRKSRC}/lib/runtime_tools/c_src/*.d \
		${WRKSRC}/lib/runtime_tools/examples/*.d \
		${STAGEDIR}${DATADIR}/dtrace

post-install-JAVA-off:
	${RM} -r ${STAGEDIR}${PREFIX}/lib/erlang/lib/jinterface-*

post-install-ODBC-off:
	${RM} -r ${STAGEDIR}${PREFIX}/lib/erlang/lib/odbc-*

post-install-OPENSSL-off:
	${RM} -r ${STAGEDIR}${PREFIX}/lib/erlang/lib/crypto-*
	${RM} -r ${STAGEDIR}${PREFIX}/lib/erlang/lib/ssh-*
	${RM} -r ${STAGEDIR}${PREFIX}/lib/erlang/lib/ssl-*

post-install-WX-off:
	${RM} -r ${STAGEDIR}${PREFIX}/lib/erlang/lib/debugger-*
	${RM} -r ${STAGEDIR}${PREFIX}/lib/erlang/lib/et-*
	${RM} -r ${STAGEDIR}${PREFIX}/lib/erlang/lib/observer-*
	${RM} -r ${STAGEDIR}${PREFIX}/lib/erlang/lib/wx-*

post-stage:
	${FIND} ${STAGEDIR}${PREFIX}/lib/${_ERLANG_LIB}/* -type d -empty \
		-delete
	@cd ${STAGEDIR}${PREFIX}; \
		${FIND} lib/${_ERLANG_LIB}/* ${DATADIR_REL}/* -type f -o \
		-type l | \
		${SORT} >> ${TMPPLIST}

.include <bsd.port.post.mk>
