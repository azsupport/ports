# sysutils/ipmitool of azsupport/ports in the place of the official one (aZ,
# 18.11.2026: the tools of his old server in our ports, «arcconf, ipmitool, mtr,
# trafshow, gitup эти добавь»): ipmitool 1.8.19, the official port of the pinned tree
# with its patches (files/patch-*: buffer overruns of upstream #24, #368, #389 and
# others; files/status-ipmi.sh.in, the periodic script) and its distinfo, but the
# readline of "ipmitool shell": that of azsupport (/usr/local/azsupport/lib, our ports link each
# other's shared libraries: aZ, 10.11.2026), not the package of devel/readline the
# official USES=readline takes. The open interface of the base system (/dev/ipmi, the
# ipmi(4) driver), the OpenSSL of security/openssl of this tree; without FREEIPMI (the in-band
# driver of GNU FreeIPMI: ipmi(4) does it) and DOCS (the make.conf of the build). With
# the fixes of the distributions the official port lacks: CVE-2011-4339, the PID file
# of ipmievd writable by every user, and a stack buffer overflow of "ipmitool tsol"
# (Debian, as Gentoo has them), options=no-timeout of "chassis bootparam" (Debian,
# files/patch-chassis-bootparam), and the time of a timestamp of "sel get", which
# printed its date twice (upstream after 1.8.19, as Ubuntu; files/extra-patch-*).
# Based on the FreeBSD ports. Changes: Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	ipmitool
PORTVERSION=	1.8.19
PORTREVISION=	${AZSUPPORT_STAMP:U0}
CATEGORIES=	sysutils
MASTER_SITES=	https://codeberg.org/IPMITool/${PORTNAME}/archive/:ipmi \
		LOCAL/zi/:iana
DISTFILES=	IPMITOOL_${PORTVERSION:S/./_/g}${EXTRACT_SUFX}:ipmi \
		enterprise-numbers-20240907.txt:iana
EXTRACT_ONLY=	IPMITOOL_${PORTVERSION:S/./_/g}${EXTRACT_SUFX}

MAINTAINER=	github@azsupport.com
COMMENT=	CLI to manage IPMI systems (of azsupport/ports)
WWW=		https://codeberg.org/IPMITool/ipmitool \
		https://github.com/azsupport/ports

LICENSE=	BSD3CLAUSE
LICENSE_FILE=	${WRKSRC}/COPYING

# libreadline.so of azsupport; configure finds it by AC_SEARCH_LIBS (readline, then edit:
# the libedit of the base system, which the -L of ${WRKDIR}/azsupport keeps away)
BUILD_DEPENDS=	${AZSUPPORT_PREFIX}/lib/libreadline.so:azsupport/azsupport
RUN_DEPENDS=	${AZSUPPORT_PREFIX}/lib/libreadline.so:azsupport/azsupport

USES=		autoreconf libtool cpe gmake ssl
CPE_VENDOR=	sun
GNU_CONFIGURE=	yes
GNU_CONFIGURE_MANPREFIX=	${PREFIX}/share
PLIST_FILES=	bin/ipmitool \
		share/man/man1/ipmitool.1.gz \
		share/man/man8/ipmievd.8.gz \
		sbin/ipmievd \
		share/ipmitool/oem_ibm_sel_map \
		share/ipmitool/enterprise-numbers \
		${PERIODIC_DIR}/400.status-ipmi
SUB_FILES=	status-ipmi.sh
PORTDOCS=	AUTHORS COPYING ChangeLog README

PERIODIC_DIR=	etc/periodic/daily

OPTIONS_DEFINE=	FREEIPMI DOCS
FREEIPMI_DESC=	Enable support for freeipmi

WRKSRC=		${WRKDIR}/${PORTNAME}

CFLAGS+=	-I${OPENSSLINC}
LDFLAGS+=	-L${OPENSSLLIB}
# the headers and the library of readline of azsupport alone (links in ${WRKDIR}/azsupport), not
# the include directory of azsupport with its other headers (iconv.h of GNU libiconv), and
# its run path
CPPFLAGS+=	-I${WRKDIR}/azsupport/include
LDFLAGS+=	-L${WRKDIR}/azsupport/lib -Wl,-rpath,${AZSUPPORT_PREFIX}/lib

.if exists(/usr/include/sys/ipmi.h)
CONFIGURE_ARGS+=	--enable-intf-open
.else
CONFIGURE_ARGS+=	--disable-intf-open
.endif

# the shell required: configure fails without readline
CONFIGURE_ARGS+=	--enable-ipmishell IANADIR=${DATADIR}
EXTRA_PATCHES=	${FILESDIR}/extra-patch-CVE-2011-4339:-p1 \
		${FILESDIR}/extra-patch-sel-timestamp:-p1 \
		${FILESDIR}/extra-patch-tsol-buffer-overflow:-p1
DOCS_EXTRA_PATCHES_OFF=	${PATCHDIR}/extra-patch-Makefile.in

FREEIPMI_LIB_DEPENDS=	libfreeipmi.so:sysutils/freeipmi
FREEIPMI_CPPFLAGS=	-I${LOCALBASE}/include
FREEIPMI_LDFLAGS=	-L${LOCALBASE}/lib
FREEIPMI_CONFIGURE_ENABLE=	intf-free

.include <bsd.port.options.mk>

pre-configure:
	@${MKDIR} ${WRKDIR}/azsupport/include ${WRKDIR}/azsupport/lib
	${LN} -sf ${AZSUPPORT_PREFIX}/include/readline ${WRKDIR}/azsupport/include/readline
	${LN} -sf ${AZSUPPORT_PREFIX}/lib/libreadline.so ${WRKDIR}/azsupport/lib/libreadline.so

post-install:
	@${MKDIR} ${STAGEDIR}${PREFIX}/${PERIODIC_DIR}
	${INSTALL_SCRIPT} ${WRKDIR}/status-ipmi.sh \
		${STAGEDIR}${PREFIX}/${PERIODIC_DIR}/400.status-ipmi
	${INSTALL_DATA} ${DISTDIR}/enterprise-numbers-20240907.txt \
		${STAGEDIR}${DATADIR}/enterprise-numbers

.include <bsd.port.mk>
