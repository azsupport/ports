# net-mgmt/nagios-check_snmp_mem: check_snmp_mem of nagios-bsnmp, the plugin of Nagios that checks the memory and the
# swap of a host (UCD-SNMP-MIB: bsnmpd with the module of bsnmp-ucd) with bsnmpget(1) of the base system, in the place of
# check_snmp_mem.pl of the Manubulon SNMP plugins (Patrick Proy; Perl and Net::SNMP): the options, thresholds, status
# line, performance data and exit codes of its version 1.5 and -P of its release 2.1.0, so that its commands change in
# the name of the script alone (aZ, 16.12.2026 21:42: the plugins put by hand on the server, as ports; 19.12.2026 18:47:
# a port of its own; 20:02: the name without .pl). The news of its upstream: the release and github rows of
# manubulon-snmp and the page of Nagios Exchange in freebsd/upstream.conf of the fork. What the five ports of
# nagios-bsnmp share: Makefile.common of net-mgmt/nagios-check_bsnmp.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	check_snmp_mem
COMMENT=	Nagios plugin to check memory and swap by SNMP with bsnmpget

.include "${.CURDIR:H}/nagios-check_bsnmp/Makefile.common"

.include <bsd.port.mk>
