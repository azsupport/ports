# net-mgmt/bsnmp-ucd of azsupport/ports: the official port (Mk/azbsd-official.mk), a
# module of bsnmpd(1) of the base system, the agent that MRTG polls (aZ, 14.12.2026: MRTG
# on bsnmpd, nothing of net-snmp). With two files the official port leaves out, in the
# places its author meant for them (aZ, 15.12.2026 10:28: «сделай путь который задумывался
# и конфликт портов сделай»): its Makefile (lines 19-24 of 0.4.5, since trociny/bsnmp-ucd
# 4f91775 of 11.10.2013) installs them only with INSTALL_DEFS and INSTALL_BMIBS, as the
# DEFS and BMIBS of bsd.snmpmod.mk, which puts them into ${SHAREDIR}/snmp/defs and
# ${SHAREDIR}/snmp/mibs (share/mk/bsd.snmpmod.mk of the base system, lines 24-32), beside
# the definitions and MIBs of the modules of the base system; the MAKE_ARGS= of the
# official Makefile is an assignment, so they are installed here, under PREFIX:
# - share/snmp/mibs/UCD-SNMP-MIB.txt, the text of UCD-SNMP-MIB, for the LoadMIBs of MRTG
#   (memTotalReal.0 and the other names of 1.3.6.1.4.1.2021 in its targets): that of
#   net-snmp 5.9.5.2, not that of the archive (aZ, 15.12.2026 11:16: «обновитв нашем порте
#   до последней версии»). The archive has the MIB of 22.11.2006 (LAST-UPDATED
#   200611220000Z, 46150 bytes), net-snmp 5.9.5.2 that of 21.08.2020 (202008210000Z, 53419
#   bytes, as in its master), with 17 names more and none changed: the 64-bit memory objects
#   memTotalSwapX ... memCachedX (2016), memSysAvail (2020), ssCpuNumCpus (2014),
#   ssCpuRawSteal, ssCpuRawGuest and ssCpuRawGuestNice (2011), the agent OIDs aix, macosx and
#   dragonfly; the 164 names of the old file have the same OIDs in SNMP_util of MRTG 2.17.10.
#   It takes HCNUM-TC (CounterBasedGauge64), which only a MIB compiler needs (smilint, the
#   tools of net-snmp, which have it), not MRTG. From the distfile of net-snmp, that of
#   net-mgmt/net-snmp of this tree: NETSNMP_VERSION below follows the version of that port
#   (the official one at the pin of tools/build.sh), the same file, the sites of its
#   official Makefile (SF/net-snmp/net-snmp/<version> and ZI, the group netsnmp here) and its
#   two lines of distinfo, so that the builds fetch it once. The archive of bsnmp-ucd alone is
#   extracted (EXTRACT_ONLY), of that of net-snmp only the MIB and COPYING (post-extract).
#   net-snmp installs a file of that path, the one file of the two packages in common, so
#   they conflict (CONFLICTS_INSTALL here and in net-mgmt/net-snmp of this tree; aZ,
#   15.12.2026 10:23: «выходит что эти файлы по дефолту не ложили потому чтобы не иметь
#   конфликтов с net-snmp портом»): net-snmp stays in the tree for Nagios (aZ, 14.12.2026
#   18:47) until Nagios too moves to bsnmpd (aZ, 15.12.2026 10:29: «nagios тоже переведем на
#   bsnmp»);
# - share/snmp/defs/ucd_tree.def, the tree of the module, for -i of bsnmpget and bsnmpwalk
#   (the same names in their requests and output): the directory of definitions that
#   bsnmptools search themselves, /usr/share/snmp/defs and /usr/local/share/snmp/defs (paths[]
#   of usr.sbin/bsnmpd/tools/libbsnmptools/bsnmpimport.c, for the #include of a .def file),
#   where net-snmp installs nothing, and without the "-" that bsnmptools refuse in the path
#   of a file (aZ, 15.12.2026 10:23: «Раз в дефолтном пути нет «-» то и наш патч не нужен.
#   Возращай файл в дефолтное место»). By its absolute path:
#     bsnmpwalk -i /usr/local/share/snmp/defs/ucd_tree.def -s public@host memory
#   a bare -i ucd_tree.def is looked up in /usr/share/snmp/defs alone (parse_flist of
#   bsnmptools.c puts SNMP_DEFS_DIR, "/usr/share/snmp/defs/" of bsnmptools.h, before a name
#   that begins with a letter); -I joins path and file as they are, so its path ends in "/":
#   -I path=/usr/local/share/snmp/defs/,file=ucd_tree.def.
# The licences, all of them (LICENSE_COMB multi): BSD2CLAUSE, the module (the notices of its
# sources; the archive has no file of a licence), and MIT-CMU, UCD-SNMP-MIB.txt: the file
# has no notice of its own, it is the MIB of UC Davis (ORGANIZATION of its MODULE-IDENTITY)
# kept by the net-snmp project, under part 1 of COPYING of net-snmp, "CMU/UCD copyright
# notice: (BSD like)", the CMU License of SPDX (MIT-CMU; its id Net-SNMP, the whole COPYING,
# is deprecated), not a licence the framework knows (Mk/bsd.licenses.db.mk at the pin), so
# named here, with COPYING of net-snmp 5.9.5.2 as its file. LICENSE on the command line of
# make (.MAKEFLAGS), which the LICENSE= of the official Makefile does not replace. The builds
# of this tree have DISABLE_LICENSES (tools/make.conf.in): the package gets LICENSE and
# LICENSE_COMB in its manifest (licenses, licenselogic), the rest serves the framework of
# the licences where it is on.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net-mgmt/bsnmp-ucd

NETSNMP_VERSION=	5.9.5.2
NETSNMP_DISTFILE=	net-snmp-${NETSNMP_VERSION}.tar.gz
MASTER_SITES=	SF/net-snmp/net-snmp/${NETSNMP_VERSION}:netsnmp ZI:netsnmp
DISTFILES=	${NETSNMP_DISTFILE}:netsnmp
EXTRACT_ONLY=	${_DISTFILES:N${NETSNMP_DISTFILE}}
DISTINFO_FILE=	${.CURDIR}/distinfo

.MAKEFLAGS:	LICENSE="BSD2CLAUSE MIT-CMU"
LICENSE_COMB=	multi
LICENSE_NAME_MIT-CMU=	CMU License (part 1 of COPYING of net-snmp: the CMU/UCD notice)
LICENSE_FILE_MIT-CMU=	${WRKDIR}/net-snmp-${NETSNMP_VERSION}/COPYING
LICENSE_PERMS_MIT-CMU=	dist-mirror dist-sell pkg-mirror pkg-sell auto-accept
LICENSE_DISTFILES_BSD2CLAUSE=	${EXTRACT_ONLY}
LICENSE_DISTFILES_MIT-CMU=	${NETSNMP_DISTFILE}

CONFLICTS_INSTALL=	net-snmp # share/snmp/mibs/UCD-SNMP-MIB.txt

PLIST_FILES+=	share/snmp/defs/ucd_tree.def share/snmp/mibs/UCD-SNMP-MIB.txt

post-extract:
	${TAR} -xf ${_DISTDIR}/${NETSNMP_DISTFILE} -C ${WRKDIR} --no-same-owner --no-same-permissions \
		net-snmp-${NETSNMP_VERSION}/mibs/UCD-SNMP-MIB.txt net-snmp-${NETSNMP_VERSION}/COPYING

post-install:
	@${MKDIR} ${STAGEDIR}${PREFIX}/share/snmp/defs ${STAGEDIR}${PREFIX}/share/snmp/mibs
	${INSTALL_DATA} ${WRKSRC}/ucd_tree.def ${STAGEDIR}${PREFIX}/share/snmp/defs
	${INSTALL_DATA} ${WRKDIR}/net-snmp-${NETSNMP_VERSION}/mibs/UCD-SNMP-MIB.txt \
		${STAGEDIR}${PREFIX}/share/snmp/mibs

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
