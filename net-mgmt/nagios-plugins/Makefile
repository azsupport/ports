# net-mgmt/nagios-plugins of azsupport/ports in the place of the official one (its Makefile,
# pkg-descr, pkg-plist and files/ at freebsd-ports f8c5246e, the pin of tools/build.sh): the
# plugins of Nagios, those of net-mgmt/nagios4 (NAGPLUGINS; aZ, 16.12.2026 21:09: «делаем
# свой порт nagios и nagios-plugins»), 2.5 in the place of the 2.4.4 of the official port
# (aZ, 16.12.2026 23:47: «берём»), with the options of the Nagios of aZ but NETSNMP (aZ,
# 15.12.2026 10:29: «nagios тоже переведем на bsnmp»: check_snmp and check_hpjd run snmpget of
# net-snmp, out of this tree; net-mgmt/nagios-check_bsnmp in the place of check_snmp):
# DNS_BINDTOOLS (check_dig and check_dns on dig and nslookup of dns/bind-tools of this tree),
# EXTRAOPTS, FPING (check_fping on fping of net/fping of this tree), IPV6, MYSQL (check_mysql
# and check_mysql_query on the client of databases/mariadb1011-client, the mysql of
# DEFAULT_VERSIONS of tools/make.conf.in); DNS_BASE, NETSNMP and NLS off (NLS: the
# translations, off in every port of this tree, aZ 15.11.2026), DBI, LDAP, PGSQL, QSTAT,
# RADIUS and SSH_PORTABLE off as in the official default. The Perl plugins on Net::SNMP
# (check_ifstatus, check_ifoperstatus) are in the package as in the official one without
# NETSNMP, without Net::SNMP (aZ, 16.12.2026 21:43: away from net-snmp, the plugins of SNMP
# on bsnmpget).
# 2.5 over 2.4.4: the fixes of 2.4.5-2.4.12 and 2.5 (NEWS): check_dns writes the query type
# into a buffer of 32 bytes (-q CNAME wrote one byte past the 16 of 2.4.4 and aborted with
# the _FORTIFY_SOURCE=2 of our builds) and its reverse lookups work again, check_http does
# not crash when SSL fails, check_snmp, check_icmp, check_ssh, check_dig (fuzzy matching of
# -a by default again, -e exact), check_swap, check_procs, check_by_ssh (no ProxyCommand,
# LocalCommand or PermitLocalCommand in -o), check_ntp.pl, check_log, check_mailq; the same
# files installed as 2.4.4 (the pkg-plist of the official port).
# The patches of the official port, each checked on 2.5 with patch --dry-run -F0 (no fuzz,
# no offset; the line at the top of each): five as they are; patch-locale,
# patch-plugins-root_Makefile.in and patch-plugins-root_check_icmp.c written again at the
# lines of 2.5 (the same changes, they applied with offsets); the second hunk of
# patch-plugins-scripts_check__ntp.pl redone (the line before it changed in 2.4.7). Not here:
# the patch-configure of the official port (the ps of FreeBSD with jid: the configure of
# upstream has that block since before 2.4.4, after the two of cgroup, which the ps of FreeBSD
# does not match, and picks it: "/bin/ps -axwo 'stat uid pid ppid jid ...'"; the patch of 2019
# added it twice on 2.4.4 and does not apply on 2.5), extra-patch-dig-to-drill.diff of DNS_BASE
# (off: OPTIONS_EXCLUDE). Ours, files/patch-configure: the release read by cat, not by $(< ) of
# bash, which /bin/sh of FreeBSD reads as nothing (the version of every plugin was empty:
# "check_dummy v (nagios-plugins 2.5)").
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	nagios-plugins
DISTVERSION=	2.5
PORTREVISION=	${AZBSD_STAMP:U0}
PORTEPOCH=	1
CATEGORIES=	net-mgmt
MASTER_SITES=	https://github.com/${PORTNAME}/${PORTNAME}/releases/download/release-${DISTVERSION}/ \
		LOCAL/mat/${PORTNAME}

MAINTAINER=	github@azsupport.com
COMMENT=	Plugins for Nagios (of azsupport/ports)
WWW=		https://nagios-plugins.org/

LICENSE=	GPLv3
LICENSE_FILE=	${WRKSRC}/COPYING

USES=		charsetfix gmake libtool perl5 ssl
USE_SUBMAKE=	yes

GNU_CONFIGURE=	yes

CONFIGURE_ARGS+=	--datadir=${PREFIX}/share \
			--libexecdir=${PREFIX}/libexec/nagios \
			--localstatedir=${NAGIOSDIR} \
			--prefix=${PREFIX} \
			--sbindir=${PREFIX}/${NAGIOSWWWDIR}/cgi-bin \
			--sysconfdir=${PREFIX}/etc/nagios \
			--with-cgiurl=${NAGIOSCGIURL} \
			--with-nagios-group=${NAGIOSGROUP} \
			--with-nagios-user=${NAGIOSUSER} \
			--with-perl=${PERL}

# Also, force some commands with their expected paths so that they don't get
# disabled.
CONFIGURE_ARGS+=	--with-ping-command="/sbin/ping -n -t %d -c %d %s" \
			--with-ping6-command="/sbin/ping6 -n -t %d -c %d %s" \
			ac_cv_path_PATH_TO_PING6=/sbin/ping6 \
			ac_cv_path_PATH_TO_PING=/sbin/ping \
			ac_cv_path_PATH_TO_QMAIL_QSTAT=/var/qmail/bin/qmail-qstat \
			ac_cv_path_PATH_TO_SMBCLIENT=${LOCALBASE}/bin/smbclient \
			ac_cv_path_PATH_TO_SUDO=${LOCALBASE}/bin/sudo

CPPFLAGS+=	-I${LOCALBASE}/include
LIBS+=		-L${LOCALBASE}/lib

CONFLICTS_INSTALL=	monitoring-plugins

OPTIONS_DEFINE=		DBI EXTRAOPTS FPING IPV6 LDAP MYSQL NETSNMP NLS PGSQL \
			QSTAT RADIUS SSH_PORTABLE
OPTIONS_DEFAULT=	DNS_BASE EXTRAOPTS
OPTIONS_SINGLE=		DNS
OPTIONS_SINGLE_DNS=	DNS_BASE DNS_BINDTOOLS
OPTIONS_SUB=		yes
OPTIONS_SLAVE=		DNS_BINDTOOLS EXTRAOPTS FPING IPV6 MYSQL
OPTIONS_EXCLUDE=	DNS_BASE NETSNMP NLS

DBI_DESC=		Check database using DBI
DNS_BASE_DESC=		Use drill for check_dig, check_dns not available
DNS_BINDTOOLS_DESC=	Use dig and nslookup from dns/bind-tools
DNS_DESC=		Configuration of check_dig and check_dns
EXTRAOPTS_DESC=		Parsing of plugins ini config files for extra options
FPING_DESC=		Support for non-flooding fast ping (check_fping)
LDAP_DESC=		OpenLDAP support (check_ldap)
MYSQL_DESC=		MySQL support (check_mysql)
NETSNMP_DESC=		SNMP support (check_snmp)
PGSQL_DESC=		PostgreSQL support (check_pgsql)
QSTAT_DESC=		Game server query support (check_game)
RADIUS_DESC=		Radius support (check_radius)
SSH_PORTABLE_DESC=	Build check_ssh with ports openssh (instead of base)

DBI_LIB_DEPENDS=	libdbi.so:databases/libdbi
DBI_CONFIGURE_WITH=	dbi

DNS_BASE_CONFIGURE_ON=	--with-dig-command=/usr/bin/drill \
			ac_cv_path_PATH_TO_NSLOOKUP=

DNS_BINDTOOLS_BUILD_DEPENDS=	${LOCALBASE}/bin/dig:dns/bind-tools
DNS_BINDTOOLS_RUN_DEPENDS=	${DNS_BINDTOOLS_BUILD_DEPENDS}
DNS_BINDTOOLS_CONFIGURE_ON=	--with-dig-command=${LOCALBASE}/bin/dig \
				--with-nslookup-command=${LOCALBASE}/bin/nslookup

EXTRAOPTS_CONFIGURE_ENABLE=	extra-opts

FPING_BUILD_DEPENDS=	fping:net/fping
FPING_RUN_DEPENDS=	fping:net/fping
FPING_CONFIGURE_OFF=	ac_cv_path_PATH_TO_FPING6= \
			ac_cv_path_PATH_TO_FPING=

IPV6_CONFIGURE_WITH=	ipv6

LDAP_USES=		ldap
LDAP_CONFIGURE_WITH=	ldap

MYSQL_USES=		mysql
MYSQL_CONFIGURE_WITH=	mysql=${LOCALBASE}

NETSNMP_BUILD_DEPENDS=	p5-Net-SNMP>=0:net-mgmt/p5-Net-SNMP \
			snmpcheck:net-mgmt/net-snmp
NETSNMP_RUN_DEPENDS=	p5-Net-SNMP>=0:net-mgmt/p5-Net-SNMP \
			snmpcheck:net-mgmt/net-snmp
NETSNMP_CONFIGURE_OFF=	ac_cv_path_PATH_TO_SNMPGET= \
			ac_cv_path_PATH_TO_SNMPGETNEXT=

NLS_USES=		gettext
NLS_CONFIGURE_ENABLE=	nls

PGSQL_USES=		pgsql
PGSQL_CONFIGURE_WITH=	pgsql=${LOCALBASE}

QSTAT_BUILD_DEPENDS=	qstat:games/qstat
QSTAT_RUN_DEPENDS=	qstat:games/qstat
QSTAT_CONFIGURE_OFF=	ac_cv_path_PATH_TO_QSTAT= \
			ac_cv_path_PATH_TO_QUAKESTAT=

RADIUS_LIB_DEPENDS=	libradiusclient-ng.so:net/radiusclient
RADIUS_CONFIGURE_WITH=	radius

SSH_PORTABLE_BUILD_DEPENDS=	${LOCALBASE}/bin/ssh:security/openssh-portable
SSH_PORTABLE_RUN_DEPENDS:=	${SSH_PORTABLE_BUILD_DEPENDS}
SSH_PORTABLE_CONFIGURE_ON=	--with-ssh-command=${LOCALBASE}/bin/ssh

NAGIOSUSER?=	nagios
NAGIOSGROUP?=	nagios
NAGIOSDIR?=	/var/spool/nagios

NAGIOSWWWDIR?=	www/nagios
NAGIOSHTMURL?=	/nagios
NAGIOSCGIURL?=	${NAGIOSHTMURL}/cgi-bin

.include <bsd.port.options.mk>

.if !exists(/usr/bin/ssh) && empty(PORT_OPTIONS:MSSH_PORTABLE)
PLIST_SUB+=	SSH="@comment "
.else
PLIST_SUB+=	SSH=""
.endif

post-patch:
# add a fake PATH so that it gets set to a correct value during build.
	@${REINPLACE_CMD} -e "s|$$ENV{'PATH'}=''|$$ENV{'PATH'}='foo'|; \
		s|/usr/bin/|${LOCALBASE}/bin/|g" \
		${WRKSRC}/plugins-scripts/*.pl

.include <bsd.port.mk>
