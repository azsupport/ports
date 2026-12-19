# net-mgmt/nagios-check_bsnmp: plugins of Nagios on bsnmpget(1) of the FreeBSD base system, so
# that the server of Nagios needs neither net-snmp nor Perl with Net::SNMP for SNMP (aZ,
# 15.12.2026 10:29: «nagios тоже переведем на bsnmp»; 16.12.2026 21:42 on the plugins put by
# hand: «руками, делай порты»; 21:43: «мы же уходим от snmpd»). Each takes the name, the
# options, the thresholds, the status line, the performance data and the exit codes of the
# plugin it replaces, so that its commands stay as they are:
# - check_bsnmp: check_snmp of nagios-plugins (snmpget of net-snmp; -H, -o, -C, -w, -c, -u,
#   -l, -P 1|2c, -t, -p; -e, -D, -O, -m);
# - check_snmp_mem.pl: check_snmp_mem.pl 1.5 of nagios-snmp-plugins (Manubulon), the memory
#   and the swap of UCD-SNMP-MIB (the module of bsnmp-ucd of bsnmpd);
# - check_iftraffic64: check_iftraffic64 (check_iftraffic.pl .73 of Netways, Greg Frater), the
#   traffic of an interface since its last check, its state files in
#   /var/spool/nagios/check_iftraffic64 (or -s);
# - check_bandwidth3: check_bandwidth3 3.0.0rc2 (Jonathan Wright), the bandwidth of one or
#   more interfaces;
# - check_freebsd_version.sh: the plugin of aZ, the version of FreeBSD in sysDescr.0 (15.1 OK,
#   15.0 WARNING, else CRITICAL), its community the second argument.
# The plugins that were Perl ask by SNMPv2c with a community (also where the command asked
# SNMPv1: aZ, 17.12.2026 00:41, «ok» to «Наши плагины и mrtg-hostcfg будут ходить по v2c и v3.
# Замена check_snmp_mem без -2 пойдёт по v2c») and by SNMPv3 (HMAC-MD5 or SHA1, AES-128:
# what bsnmpd and bsnmpget of FreeBSD 15 do; their DES needs the legacy provider of OpenSSL
# 3). Scripts of /bin/sh and awk of the base system: their part of SNMP is one file,
# files/bsnmp-common.awk, which do-build puts into each (the line @BSNMP_COMMON@), so that
# each plugin is one file. No ELF file, no dependency (bsnmpget is in the base system unless
# it is built WITHOUT_BSNMP). The cc of the base system (AZBSD_CLANG=base, Mk/bsd.overlay.mk):
# with nothing to compile, no devel/llvm<N> among the dependencies of its build, which the
# overlay gives the other ports.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	check_bsnmp
PORTVERSION=	261217
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	net-mgmt
PKGNAMEPREFIX=	nagios-
DISTFILES=

MAINTAINER=	github@azsupport.com
COMMENT=	Nagios plugins to check SNMP values with bsnmpget of the base system
WWW=		https://github.com/azsupport/ports

LICENSE=	BSD2CLAUSE

AZBSD_CLANG=	base

NO_ARCH=	yes
NO_WRKSUBDIR=	yes

AWK_PLUGINS=	check_snmp_mem.pl check_iftraffic64 check_bandwidth3
SUB_FILES=	check_bsnmp ${AWK_PLUGINS}
SUB_LIST=	PORTVERSION=${PORTVERSION}

PLIST_FILES=	libexec/nagios/check_bsnmp \
		${AWK_PLUGINS:S|^|libexec/nagios/|} \
		libexec/nagios/check_freebsd_version.sh

do-build:
.for f in ${AWK_PLUGINS}
	${SED} -e '/^@BSNMP_COMMON@$$/r ${FILESDIR}/bsnmp-common.awk' \
	    -e '/^@BSNMP_COMMON@$$/d' ${WRKDIR}/${f} > ${WRKDIR}/${f}.sh
	@if ${GREP} -q -e '@BSNMP_COMMON@' -e '%%[A-Z]*%%' ${WRKDIR}/${f}.sh; then \
		${ECHO_MSG} "===> ${f}: @BSNMP_COMMON@ or %%...%% left"; ${FALSE}; fi
	/bin/sh -n ${WRKDIR}/${f}.sh
.endfor

do-install:
	@${MKDIR} ${STAGEDIR}${PREFIX}/libexec/nagios
	${INSTALL_SCRIPT} ${WRKDIR}/check_bsnmp ${STAGEDIR}${PREFIX}/libexec/nagios
.for f in ${AWK_PLUGINS}
	${INSTALL_SCRIPT} ${WRKDIR}/${f}.sh ${STAGEDIR}${PREFIX}/libexec/nagios/${f}
.endfor
	${INSTALL_SCRIPT} ${FILESDIR}/check_freebsd_version.sh ${STAGEDIR}${PREFIX}/libexec/nagios

.include <bsd.port.mk>
