# net-mgmt/nagios-check_iftraffic64: check_iftraffic64 of nagios-bsnmp, the plugin of Nagios that checks the average
# traffic of an interface since its last check (IF-MIB, 64-bit counters) with bsnmpget(1) of the base system, in the
# place of check_iftraffic64 of Greg Frater (after check_iftraffic.pl of Gerd Mueller, Netways; Perl and Net::SNMP): the
# options, state files, thresholds, status line, performance data and exit codes of its version .73 and the options of
# SNMPv3 of its .77, so that its commands (negate -s ... -B -w -c) stay as they are (aZ, 16.12.2026 21:42; 19.12.2026
# 18:47: a port of its own). The news of its upstream: the rows of its page of Nagios Exchange and of its packaging by
# Jan Wagner in freebsd/upstream.conf of the fork. What the five ports of nagios-bsnmp share: Makefile.common of
# net-mgmt/nagios-check_bsnmp.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	check_iftraffic64
COMMENT=	Nagios plugin to check the traffic of an interface by SNMP with bsnmpget

.include "${.CURDIR:H}/nagios-check_bsnmp/Makefile.common"

.include <bsd.port.mk>
