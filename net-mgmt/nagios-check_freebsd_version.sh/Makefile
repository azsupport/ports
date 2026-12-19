# net-mgmt/nagios-check_freebsd_version.sh: check_freebsd_version.sh of nagios-bsnmp, aZ's plugin of Nagios that checks
# the version of FreeBSD of a host by SNMP (sysDescr.0) with bsnmpget(1) of the base system: OK from the version of -w
# on (15.1), WARNING from that of -c on (15.0), CRITICAL below; its two arguments (the host, the community) kept, the
# options of check_snmp, SNMPv3 (aZ, 19.12.2026 18:47: a port of its own, a finished program). Ours, no upstream. What
# the five ports of nagios-bsnmp share: Makefile.common of net-mgmt/nagios-check_bsnmp.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	check_freebsd_version.sh
COMMENT=	Nagios plugin to check the FreeBSD version of a host by SNMP

.include "${.CURDIR:H}/nagios-check_bsnmp/Makefile.common"

.include <bsd.port.mk>
