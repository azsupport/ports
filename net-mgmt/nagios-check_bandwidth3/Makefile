# net-mgmt/nagios-check_bandwidth3: check_bandwidth3 of nagios-bsnmp, the plugin of Nagios that checks the bandwidth of
# one or more interfaces of one or more hosts (IF-MIB) with bsnmpget(1) of the base system, in the place of
# check_bandwidth3 3.0.0rc2 of Jonathan Wright (Perl and Net::SNMP): its options, cache files, thresholds, status line,
# performance data and exit codes (UNKNOWN 3, not its 255), so that its commands stay as they are (aZ, 16.12.2026 21:42;
# 19.12.2026 18:47: a port of its own). The news of its upstream: the row of its page of Nagios Exchange in
# freebsd/upstream.conf of the fork (no release since 2009). What the five ports of nagios-bsnmp share: Makefile.common
# of net-mgmt/nagios-check_bsnmp.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	check_bandwidth3
COMMENT=	Nagios plugin to check the bandwidth of interfaces by SNMP with bsnmpget

.include "${.CURDIR:H}/nagios-check_bsnmp/Makefile.common"

.include <bsd.port.mk>
