# net-mgmt/nagios-plugins of azsupport/ports: the official port (Mk/azbsd-official.mk), the
# plugins of Nagios 2.4.4, those of net-mgmt/nagios4 (NAGPLUGINS; aZ, 16.12.2026 21:09:
# «делаем свой порт nagios и nagios-plugins»), with the options of the Nagios of aZ but
# NETSNMP (aZ, 15.12.2026 10:29: «nagios тоже переведем на bsnmp»: check_snmp and check_hpjd
# run snmpget of net-snmp, out of this tree; net-mgmt/nagios-check_bsnmp in the place of
# check_snmp): DNS_BINDTOOLS (check_dig and check_dns on dig and nslookup of dns/bind-tools
# of this tree), EXTRAOPTS, FPING (check_fping on fping of net/fping of this tree), IPV6,
# MYSQL (check_mysql and check_mysql_query on the client of databases/mariadb1011-client, the
# mysql of DEFAULT_VERSIONS of tools/make.conf.in); DNS_BASE, NETSNMP and NLS off (NLS: the
# translations, off in every port of this tree, aZ 15.11.2026), DBI, LDAP, PGSQL, QSTAT,
# RADIUS and SSH_PORTABLE off as in the official default. The Perl plugins on Net::SNMP
# (check_ifstatus, check_ifoperstatus) are in the package as in the official one without
# NETSNMP, without Net::SNMP (aZ, 16.12.2026 21:43: away from net-snmp, the plugins of SNMP
# on bsnmpget).
# A fix of upstream after 2.4.4, which the official port lacks (files/): check_dns -q of a
# type of five letters (CNAME) wrote one byte past its buffer and aborted with the
# _FORTIFY_SOURCE=2 of our builds (upstream 1cd36cf77c23 and 532838ca81c9, 2.4.5).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net-mgmt/nagios-plugins
OPTIONS_SLAVE=	DNS_BINDTOOLS EXTRAOPTS FPING IPV6 MYSQL
OPTIONS_EXCLUDE=	DNS_BASE NETSNMP NLS
EXTRA_PATCHES=	${.CURDIR}/files/extra-patch-plugins_check__dns.c

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
