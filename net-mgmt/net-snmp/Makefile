# net-mgmt/net-snmp of azsupport/ports: the official port (Mk/azbsd-official.mk; aZ,
# 20.11.2026: the tools of Nagios and MRTG, «максимум что я юзать буду так это в нагиосе
# и мртг», and snmpd not run: «он же демоном у меня не будет, а только как консольная
# утилита для мртг и нагиоса»), net-snmp 5.9.5.2 on the OpenSSL of security/openssl of this tree,
# without libpkg: snmpget, snmpwalk and the others with libnetsnmp; snmpd is in the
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
# Without libpkg, so that the package does not depend on pkg (aZ, 13.12.2026 12:41: «а может
# выковыряем из snmpd поддержку libpkg чтобы сократить зависимости pkg?»): NOLIBPKG on, so
# configure finds neither pkg.h nor libpkg; the -lpkg it found went into its LIBS, which
# links the tools as well as snmpd (snmpget loaded libpkg.so.4: the test of run
# 49069464546). The hrSWInstalledTable of HOST-RESOURCES-MIB of snmpd then names the
# entries of /var/db/pkg (local.sqlite...), not the packages. The official Makefile takes
# libpkg whatever the option (LIB_DEPENDS= libpkg.so:${PKG_ORIGIN}, its only LIB_DEPENDS
# at f8c5246e), so LIB_DEPENDS is given on the command line of make (.MAKEFLAGS), empty,
# which the assignments of the official Makefile and of its USES do not change (as
# emulators/virtualbox72): a library the official port adds there one day is to be named
# here. pkg is then what every port takes to be packaged (PKG_DEPENDS): the official
# package in the chroot of the build, not ours (tools/build.sh), and nothing of pkg in the
# package. The post-configure of the official Makefile defines HAVE_PKG_H whatever the
# option (swinst_pkginfo.c then includes pkg.h, for nothing): post-configure-NOLIBPKG-on,
# after it, undefines it, and stops the build if configure found libpkg all the same. The
# -I${PKG_PREFIX}/include and -L${PKG_PREFIX}/lib of the official Makefile stay: no
# makefile of the framework defines PKG_PREFIX, they are -I/include and -L/lib.
# With the security fixes of upstream that no release of 5.9 has, from its master (in
# 5.10.pre3 and later; 29.11.2026, see the files): CVE-2026-138295 and the other bounds
# of the index parsing of the VACM of snmpd, the read past a value formatted with a
# DISPLAY-HINT in libnetsnmp (the tools), the use after free and the state transition
# of AgentX.
# The configuration root's, read by the group of the program (aZ, 08.12.2026
# 15:41, as textproc/manticore): the package installs none, read by snmpd, which reads it again at a reload after its -u snmpd;
# the rc script warns when that user can change it, with the commands.
# It conflicts with net-mgmt/bsnmp-ucd of this tree (CONFLICTS_INSTALL, and there too): both
# install share/snmp/mibs/UCD-SNMP-MIB.txt, UCD-DISKIO-MIB.txt and HOST-RESOURCES-MIB.txt (here
# %%DATADIR%%/mibs/UCD-SNMP-MIB.txt, UCD-DISKIO-MIB.txt and HOST-RESOURCES-MIB.txt of the
# pkg-plist of the official port), the three files of the two packages in common: bsnmp-ucd
# puts the MIBs of its module and that of the module hostres of bsnmpd, these of net-snmp
# 5.9.5.2, where the author of the module meant them (aZ, 15.12.2026 10:23: «выходит что эти
# файлы по дефолту не ложили потому чтобы не иметь конфликтов с net-snmp портом»; 10:28:
# «сделай путь который задумывался и конфликт портов сделай»; 11:16, 11:35 and 12:47: the
# MIBs of net-snmp 5.9.5.2 for the targets of MRTG). MRTG polls bsnmpd with bsnmp-ucd, and
# Nagios moves to bsnmpd too (aZ, 15.12.2026 10:29: «nagios тоже переведем на bsnmp»).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net-mgmt/net-snmp
CONFLICTS_INSTALL=	bsnmp-ucd # share/snmp/mibs/UCD-SNMP-MIB.txt, UCD-DISKIO-MIB.txt, HOST-RESOURCES-MIB.txt
OPTIONS_SLAVE=	MFD_REWRITES NOLIBPKG
OPTIONS_EXCLUDE=	DUMMY NEWSYSLOG PERL PERL_EMBEDDED SMUX
.MAKEFLAGS:	LIB_DEPENDS=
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

post-configure-NOLIBPKG-on:
	@if ${GREP} -q '^#define HAVE_LIBPKG' ${WRKSRC}/include/net-snmp/net-snmp-config.h; then \
		${ECHO_MSG} "===> configure found libpkg, NOLIBPKG is on"; ${FALSE}; fi
	@${REINPLACE_CMD} -e 's|^#define HAVE_PKG_H 1$$|/* #undef HAVE_PKG_H */|' \
		${WRKSRC}/include/net-snmp/net-snmp-config.h

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
