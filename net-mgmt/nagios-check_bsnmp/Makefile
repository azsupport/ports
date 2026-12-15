# net-mgmt/nagios-check_bsnmp: check_bsnmp, a plugin of Nagios on bsnmpget(1) of the FreeBSD
# base system in the place of check_snmp of nagios-plugins, which runs snmpget of net-snmp
# (aZ, 15.12.2026 10:29: «nagios тоже переведем на bsnmp»): the options of check_snmp that
# the commands of Nagios give it (-H, -o, -C, -w, -c, -u, -l, -P 1|2c, -t, -p; -e, -D, -O, -m),
# its thresholds, its status line with the performance data and its exit codes, so that a
# command of check_snmp needs only the path of its plugin changed and net-snmp can leave the
# server of Nagios (its snmpget, then bsnmp-ucd there, which conflicts with it). A script of
# /bin/sh and awk of the base system (files/check_bsnmp.in): no ELF file, nothing to build,
# no dependency (bsnmpget is in the base system unless it is built WITHOUT_BSNMP). The cc of
# the base system (AZBSD_CLANG=base, Mk/bsd.overlay.mk): with nothing to compile, no
# devel/llvm<N> among the dependencies of its build, which the overlay gives the other ports.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	check_bsnmp
PORTVERSION=	261215
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	net-mgmt
PKGNAMEPREFIX=	nagios-
DISTFILES=

MAINTAINER=	github@azsupport.com
COMMENT=	Nagios plugin to check SNMP values with bsnmpget of the base system
WWW=		https://github.com/azsupport/ports

LICENSE=	BSD2CLAUSE

AZBSD_CLANG=	base

NO_BUILD=	yes
NO_ARCH=	yes
NO_WRKSUBDIR=	yes

SUB_FILES=	check_bsnmp
SUB_LIST=	PORTVERSION=${PORTVERSION}

PLIST_FILES=	libexec/nagios/check_bsnmp

do-install:
	@${MKDIR} ${STAGEDIR}${PREFIX}/libexec/nagios
	${INSTALL_SCRIPT} ${WRKDIR}/check_bsnmp ${STAGEDIR}${PREFIX}/libexec/nagios

.include <bsd.port.mk>
