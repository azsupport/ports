# net-mgmt/nagios-check_bsnmp: check_bsnmp of nagios-bsnmp, the plugin of Nagios that reads SNMP objects with bsnmpget(1)
# of the base system in the place of check_snmp of nagios-plugins (snmpget of net-snmp), with its options, thresholds,
# status line, performance data and exit codes, so that a command of check_snmp needs only the path of its plugin
# changed (aZ, 15.12.2026 10:29: «nagios тоже переведем на bsnmp»); SNMPv1, SNMPv2c and SNMPv3 (MD5 or SHA, AES).
# Until 261219 the port of all the plugins of nagios-bsnmp; each has a port of its own since (aZ, 19.12.2026 18:47).
# What the five ports share (the archive, the build, the tests): Makefile.common here.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	check_bsnmp
COMMENT=	Nagios plugin to check SNMP objects with bsnmpget of the base system

.include "${.CURDIR}/Makefile.common"

.include <bsd.port.mk>
