# net-mgmt/net-snmp of azsupport/ports: the official port (Mk/azbsd-official.mk; aZ,
# 20.11.2026: the tools of Nagios and MRTG, «максимум что я юзать буду так это в нагиосе
# и мртг», and snmpd not run: «он же демоном у меня не будет, а только как консольная
# утилита для мртг и нагиоса»), net-snmp 5.9.5.2 on the OpenSSL of security/openssl of this tree and
# the libpkg of pkg: snmpget, snmpwalk and the others with libnetsnmp; snmpd is in the
# package, should it be run one day, with MFD_REWRITES on (aZ 19:58: «включи, хуже же не
# будет, тем более вдруг демона запустить можно»: if-mib, the ifXTable with the 64-bit
# counters ifHCInOctets and ifHCOutOctets and ifName, which MRTG takes over SNMPv2c; the
# 32-bit ifInOctets of ifTable wraps in 34 seconds at 1 Gbit/s), its other options as
# they are, without:
# - PERL and PERL_EMBEDDED (the SNMP module of Perl and the perl of snmpd.conf: MRTG has
#   SNMP_Session, the Perl checks of Nagios Net::SNMP);
# - DUMMY (placeholder values where FreeBSD has none), SMUX (the SMUX of old routing
#   daemons, a TCP listener on port 199 of every address) and NEWSYSLOG (the rotation of
#   the log of snmpd; aZ 19:58: maybe later a port -newsyslog for each port with logs).
# With the security fixes of upstream that no release of 5.9 has, from its master (in
# 5.10.pre3 and later; 29.11.2026, see the files): CVE-2026-138295 and the other bounds
# of the index parsing of the VACM of snmpd, the read past a value formatted with a
# DISPLAY-HINT in libnetsnmp (the tools), the use after free and the state transition
# of AgentX.
# The configuration root's, read by the group of the program (aZ, 08.12.2026
# 15:41, as textproc/manticore): the package installs none, read by snmpd, which reads it again at a reload after its -u snmpd;
# the rc script warns when that user can change it, with the commands.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net-mgmt/net-snmp
OPTIONS_SLAVE=	MFD_REWRITES
OPTIONS_EXCLUDE=	DUMMY NEWSYSLOG PERL PERL_EMBEDDED SMUX
EXTRA_PATCHES=	${.CURDIR}/files/patch-CVE-2026-138295:-p1 \
		${.CURDIR}/files/patch-snmplib-display-hint:-p1 \
		${.CURDIR}/files/patch-agentx-master:-p1
# the rc.d scripts snmpd and snmptrapd and the message of the official port, with the
# line of aZsupport.com: files/ here (identical but for that line); not its
# net-snmp.conf of newsyslog (NEWSYSLOG, off here); the patches stay those of the
# official port (PATCHDIR)
FILESDIR=	${.CURDIR}/files
# share/snmp/snmpd.conf.example, the sample configuration of snmpd: the line of
# aZsupport.com in it too (Mk/azbsd-copyright.sh)
AZBSD_CONFIG_FILES=	share/snmp/snmpd.conf.example

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
