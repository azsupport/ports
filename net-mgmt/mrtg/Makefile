# net-mgmt/mrtg of azsupport/ports in the place of the official one (aZ, 20.11.2026):
# MRTG 2.17.10 of Tobias Oetiker, the official port of the pinned tree
# (its patches, files/mrtg_daemon.in, pkg-install, pkg-deinstall and pkg-message,
# distinfo, pkg-plist) with its options DOCS and EXAMPLES off (the OPTIONS_UNSET of
# tools/make.conf.in) and SNMPV3 on (off in the official package; aZ, 16.12.2026 21:55:
# «включаем»: SNMPv3 to the bsnmpd of the servers, 23:45: «оно должно и v2 и v3 поддерживать, а
# не только v2»), and without its option
# IPV6 (on in the official package by the default of the ports framework,
# Mk/bsd.options.mk: IO::Socket::INET6 and Socket6 for SNMP over IPv6, which MRTG does
# not do on aZ's servers; aZ, 20.11.2026: «выключай и удаляй зависимости p5 эти»); but
# rateup, which draws the graphs, on the libgd and libpng of azbsd (graphics/gd and
# graphics/png, the library ports of this tree under the official names of their packages:
# our ports link each other's shared libraries, aZ 10.11.2026; until 14.12.2026 the
# packages azbsd-gd and azbsd-png in /usr/local/azbsd/lib); SNMP_Session of net-mgmt/p5-snmp_session of this tree
# (aZ, 20.11.2026: «давай в наши порты»), not Pod::Parser and Module::CoreList, which
# the official port takes: the scripts of MRTG use Pod::Usage, which the perl 5.42 of
# this tree has without Pod::Parser, and Module::CoreList is in its core. With two
# fixes upstream made after 2.17.10, as Debian carries them: files/patch-CVE-2026-72694
# (the pid file of mrtg --daemon, which root created and chowned through a symbolic
# link of the user of the daemon) and files/patch-bin_mrtg-RouterUpTime (the options of
# a target of RouterUpTime dropped); the other fixes of Debian are in the official port
# (cfgmaker: ubiquiti, the counter value 0 of noHC) or are of its documents and builds.
# Two more fixes upstream made after 2.17.10 (the review of the patches of MRTG of
# 15.12.2026: upstream, its forks, Debian, Fedora, openSUSE, Gentoo, OpenBSD, NetBSD,
# Alpine and others): files/patch-rateup.c-prototypes (a64a832: the prototypes C23 asks
# of rateup, as Gentoo carries it) and files/patch-cfgmaker-nxos (6ed2d8f: the
# descriptions of the ports of Cisco NX-OS 10.x, which cfgmaker took for IOS 10.x). And
# files/patch-indexmaker-html5 of ours: the index page of indexmaker in HTML5, as the
# pages of mrtg are since 2.17.7 (aZ, 15.12.2026: «так же глянь патчи вывода на хтмл5 для
# мртг»; no such patch upstream, in its forks, in the distributions or on the web); and
# files/patch-mrtg-html5 of ours: the pages of mrtg in UTF-8, which they declare, for the 24
# translations of a legacy charset (their letters broken since 2.17.7), lang by Language,
# the row of avgpeak in the table of 4 columns. Both with the favicon of MRTG
# (images/favicon.ico) in data URIs, a PNG of its pixels and an SVG of them, and the
# footer one line in one style, MRTG, its authors and the copyright of the package,
# without the logo of MRTG, so a page loads no file but its graphs (aZ, 15.12.2026 03:18,
# 03:19, 08:32 and 08:33: «фавиконку еще вшей и красиво копирайты наши снизу в футере»,
# «значок бери от мртг», «вырезай как рудимент и как замедляющее открытик страницы»,
# «оформи локанично чтобы смотрелось единым целым»).
# And files/patch-rrdtool-version of ours:
# the version of RRDtool read in every form of $RRDs::VERSION (aZ, 15.12.2026 02:45:
# «ну а это пропатчишь?»): RRDtool 1.10 and later (1.11.0 of the ports of FreeBSD,
# 1.011000) came out below 1.2 as numbers, and mrtg updated their RRDs with RRDs::update,
# info and fetch, not RRDs::updatev, and without RRDCached.
# The configuration root's, read by the group of the program (aZ, 08.12.2026
# 15:41, as textproc/manticore): the package installs none, read by mrtg, which reads it again when it changes;
# the rc script warns when that user can change it, with the commands.
# MRTG polls the agents itself, with SNMP_Session, BER and SNMP_util of
# net-mgmt/p5-snmp_session (Perl on a UDP socket: no libnetsnmp loaded, no snmpget or
# snmpwalk run), and needs nothing of net-snmp (aZ, 14.12.2026 21:51: «отвязать его
# полностью от net-snmpd»): its agent is bsnmpd(1) of the base system with
# net-mgmt/bsnmp-ucd (its share/snmp/mibs/UCD-SNMP-MIB.txt for LoadMIBs); Nagios moves to
# bsnmpd too (aZ, 15.12.2026 10:29: «nagios тоже переведем на bsnmp»), and net-mgmt/net-snmp
# left this tree (aZ, 15.12.2026 14:42; MOVED). files/mrtg_daemon.in requires
# bsnmpd alone, not the snmpd of net-snmp as well (the official REQUIRE: DAEMON bsnmpd
# snmpd). And a fix of ours for bsnmpd, files/patch-cfgmaker-ifHighSpeed: bsnmpd gives
# the ifSpeed of an interface of 2**32 bit/s or more cut to 32 bits, not 4294967295,
# after which alone cfgmaker reads ifHighSpeed (10 Gbit/s: a MaxBytes of 176258176
# instead of 1250000000, the rates above it ignored); cfgmaker takes an ifHighSpeed of
# 4295 Mbit/s or more whatever ifSpeed says. The pid file of mrtg --daemon, by which the rc
# script finds the daemon (aZ, 15.12.2026: «была у меня проблема что пид не видел при
# перезапуске»): files/pkg-deinstall.in removes /var/run/mrtg on POST-DEINSTALL alone and not
# in an upgrade (pkg runs DEINSTALL of the old package there, with PKG_UPGRADE=true: the
# official script removed the pid file of the running daemon in every upgrade, and restart
# started a second daemon beside it); files/mrtg_daemon.in stops a daemon of its pid file
# that lost it before it starts one; and files/patch-daemon-pidfile of ours: the children of
# Forks removed the pid file of the daemon on their exit (oetiker/mrtg issue 113), and the
# daemon that ran itself again after an error took its own pid for another copy and quit.
# SNMPV3: EnableSnmpV3 of mrtg.cfg polls by Net::SNMP (lib/mrtg2/Net_SNMP_util.pm), with
# SnmpOptions[] per target, the SNMPv3 of USM: net-mgmt/p5-net-snmp of this tree (the official
# p5-Net-SNMP in lower case) and security/p5-crypt-rijndael, the AES Net::SNMP loads when a target
# asks for it and the official port does not name (AES-128 and HMAC-SHA1 are what bsnmpd of the base system and Net::SNMP share: bsnmpd has
# no SHA-2 and no AES-192 or 256, and its DES does not work with the OpenSSL 3 of the base system,
# which keeps DES in its legacy provider; mrtg/research/261216-snmpv3.md of azsupport/azsupport).
# And bin/mrtg-hostcfg of ours (files/mrtg-hostcfg.in; aZ, 15.12.2026 11:35: «Нужен генератор
# mrtg шаблонов по примеру как я сейчас делаю», «Все значения берём через словарь букавенных
# названий. Удаляем рудименты из моего примера»): the file of MRTG of a host, mrtg.<name>.cfg,
# made from what its bsnmpd answers to bsnmpget and bsnmpwalk of the base system with the def
# files of bsnmpd and share/snmp/defs/ucd_tree.def of net-mgmt/bsnmp-ucd, every OID by its
# name: the traffic of each interface with a public IPv4 address (MaxBytes by its ifHighSpeed),
# the load average, each disk of diskIOTable, each processor, the TCP connections, the
# processes, the memory and the swap. By default a dry run with the diff against the file there;
# --write writes it and adds to mrtg.cfg its Include and the one LoadMIBs line of the names
# (UCD-SNMP-MIB.txt, UCD-DISKIO-MIB.txt and HOST-RESOURCES-MIB.txt of net-mgmt/bsnmp-ucd); a host
# by SNMPv2c or, with --v3, by SNMPv3 (a user of USM, authPriv, AES-128: the keys of its passwords
# localized to the engine of the agent in SnmpOptions, EnableSnmpV3 in mrtg.cfg), each host as it is
# given. Not cfgmaker with templates: why, in its header.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	mrtg
DISTVERSION=	2.17.10
PORTREVISION=	${AZBSD_STAMP:U0}
PORTEPOCH=	1
CATEGORIES=	net-mgmt
MASTER_SITES=	https://github.com/oetiker/${PORTNAME}/releases/download/v${DISTVERSION}/ \
		https://oss.oetiker.ch/${PORTNAME}/pub/

MAINTAINER=	github@azsupport.com
COMMENT=	Multi-router traffic grapher (of azsupport/ports)
WWW=		https://oss.oetiker.ch/mrtg/ \
		https://github.com/azsupport/ports

LICENSE=	GPLv2

# libgd.so and libpng.so of azbsd (rateup links -lgd -lpng -lz: its configure)
LIB_DEPENDS=	libgd.so:graphics/gd \
		libpng16.so:graphics/png
RUN_DEPENDS=	p5-snmp_session>=0:net-mgmt/p5-snmp_session

USES=		perl5 shebangfix

# the headers and the libraries of gd and png of azbsd alone (links in ${WRKDIR}/azbsd), not
# the include directory of /usr/local with its other headers (iconv.h of GNU libiconv)
CONFIGURE_ARGS=	--with-gd-lib=${WRKDIR}/azbsd/lib \
		--with-gd-inc=${WRKDIR}/azbsd/include

USERS=		mrtg
GROUPS=		mrtg

MAKE_ENV+=	PERL=${PERL}
MRTG_RUNDIR?=	/var/run/mrtg
SHEBANG_FILES=	bin/cfgmaker bin/indexmaker bin/mrtg bin/mrtg-traffic-sum
perl_OLD_CMD=	/home/oetiker/.plenv/shims/perl

USE_RC_SUBR=	mrtg_daemon
SUB_FILES=	mrtg-hostcfg pkg-deinstall pkg-install pkg-message
SUB_LIST=	PERL=${PERL} \
		MRTG_RUNDIR=${MRTG_RUNDIR} \
		USERS=${USERS} \
		GROUPS=${GROUPS}
PKGINSTALL=	${WRKDIR}/pkg-install
PKGDEINSTALL=	${WRKDIR}/pkg-deinstall

GNU_CONFIGURE=	YES
CONFIGURE_ENV=	PERL=${PERL}

MANPAGE=	cfgmaker.1 indexmaker.1 mrtg-contrib.1 mrtg-faq.1 mrtg-forum.1 \
		mrtg-ipv6.1 mrtg-logfile.1 mrtg-mibhelp.1 mrtg-nt-guide.1 \
		mrtg-nw-guide.1 mrtg-reference.1 mrtg-rrd.1 mrtg-squid.1 \
		mrtg-unix-guide.1 mrtg-webserver.1 mrtg.1
MANPAGE3=	mrtglib.3

DOCS=		CHANGES COPYRIGHT MANIFEST README
EXAMPLES=	cfgmaker.pod indexmaker.pod mrtg-contrib.pod mrtg-faq.pod \
		mrtg-forum.pod mrtg-ipv6.pod mrtg-logfile.pod mrtg-mibhelp.pod \
		mrtg-nt-guide.pod mrtg-nw-guide.pod mrtg-reference.pod \
		mrtg-rrd.pod mrtg-squid.pod mrtg-unix-guide.pod mrtg.pod \
		mrtg-webserver.pod mrtglib.pod cfgmaker.txt indexmaker.txt \
		mrtg-contrib.txt mrtg-faq.txt mrtg-forum.txt mrtg-ipv6.txt \
		mrtg-logfile.txt mrtg-mibhelp.txt mrtg-nt-guide.txt \
		mrtg-nw-guide.txt mrtg-reference.txt mrtg-rrd.txt \
		mrtg-squid.txt mrtg-unix-guide.txt mrtg-webserver.txt \
		mrtg.txt mrtglib.txt
IMAGES=		favicon.ico mrtg-l.gif mrtg-l.png mrtg-m.gif mrtg-m.png \
		mrtg-r.gif mrtg-r.png mrtg-ti.gif mrtg-ti.png
SCRIPTS=	cfgmaker indexmaker mrtg mrtg-traffic-sum

OPTIONS_DEFINE=	DOCS EXAMPLES SNMPV3
OPTIONS_DEFAULT=	SNMPV3
SNMPV3_DESC=	Build with support for SNMPv3

SNMPV3_RUN_DEPENDS=	p5-net-snmp>=0:net-mgmt/p5-net-snmp \
			p5-crypt-rijndael>=0:security/p5-crypt-rijndael

PORTDOCS=	*
PORTEXAMPLES=	*

post-extract:
	@${FIND} ${WRKSRC} -type f -name "*.orig" -delete

post-patch:
	@${RM} ${WRKSRC}/lib/mrtg2/BER.pm ${WRKSRC}/lib/mrtg2/SNMP_*.pm

pre-configure:
	@${MKDIR} ${WRKDIR}/azbsd/include ${WRKDIR}/azbsd/lib
	${LN} -sf ${LOCALBASE}/include/gd*.h ${WRKDIR}/azbsd/include/
	${LN} -sf ${LOCALBASE}/lib/libgd.so ${LOCALBASE}/lib/libpng.so ${WRKDIR}/azbsd/lib/

do-install:
	@${MKDIR} ${STAGEDIR}${DOCSDIR} \
		${STAGEDIR}${EXAMPLESDIR}/doc \
		${STAGEDIR}${EXAMPLESDIR}/images \
		${STAGEDIR}${ETCDIR} \
		${STAGEDIR}${PREFIX}/${SITE_PERL_REL}
	${INSTALL_DATA} ${DOCS:S,^,${WRKSRC}/,} ${STAGEDIR}${DOCSDIR}/
	${INSTALL_DATA} ${EXAMPLES:S,^,${WRKSRC}/doc/,} \
		${STAGEDIR}${EXAMPLESDIR}/doc/
	${INSTALL_DATA} ${IMAGES:S,^,${WRKSRC}/images/,} \
		${STAGEDIR}${EXAMPLESDIR}/images/
	${INSTALL_DATA} ${WRKSRC}/contrib/mrtgmk/cfg/mrtg.cfg \
		${STAGEDIR}${ETCDIR}/mrtg.cfg.sample
	${INSTALL_DATA} ${MANPAGE:S,^,${WRKSRC}/doc/,} \
		${STAGEDIR}${PREFIX}/share/man/man1/
	${INSTALL_DATA} ${MANPAGE3:S,^,${WRKSRC}/doc/,} \
		${STAGEDIR}${PREFIX}/share/man/man3/
	cd ${WRKSRC}/lib/mrtg2 && \
		${COPYTREE_SHARE} "*.pm" ${STAGEDIR}${PREFIX}/${SITE_PERL_REL}
	${INSTALL_PROGRAM} ${WRKSRC}/bin/rateup ${STAGEDIR}${PREFIX}/bin/
	${INSTALL_SCRIPT} ${SCRIPTS:S,^,${WRKSRC}/bin/,} \
		${STAGEDIR}${PREFIX}/bin/
	${INSTALL_SCRIPT} ${WRKDIR}/mrtg-hostcfg ${STAGEDIR}${PREFIX}/bin/

.include <bsd.port.mk>
