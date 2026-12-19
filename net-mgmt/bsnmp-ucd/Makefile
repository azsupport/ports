# net-mgmt/bsnmp-ucd of azsupport/ports: the official port (Mk/azbsd-official.mk), a
# module of bsnmpd(1) of the base system, the agent that MRTG polls (aZ, 14.12.2026: MRTG
# on bsnmpd, nothing of net-snmp). With files the official port leaves out, in the places
# the author of the module meant for them (aZ, 15.12.2026 10:28: «сделай путь который
# задумывался и конфликт портов сделай»): its Makefile (lines 19-24 of 0.4.5, since
# trociny/bsnmp-ucd 4f91775 of 11.10.2013) installs its tree and its MIB only with
# INSTALL_DEFS and INSTALL_BMIBS, as the DEFS and BMIBS of bsd.snmpmod.mk, which puts them
# into ${SHAREDIR}/snmp/defs and ${SHAREDIR}/snmp/mibs (share/mk/bsd.snmpmod.mk of the base
# system, lines 24-32), beside the definitions and MIBs of the modules of the base system;
# the MAKE_ARGS= of the official Makefile is an assignment, so they are installed here,
# under PREFIX:
# - share/snmp/mibs/UCD-SNMP-MIB.txt and share/snmp/mibs/UCD-DISKIO-MIB.txt, the MIBs of
#   what the module gives (1.3.6.1.4.1.2021; its diskIOTable, 1.3.6.1.4.1.2021.13.15, is of
#   UCD-DISKIO-MIB), for the LoadMIBs of MRTG (memTotalReal.0, diskIOLA5.1 and the other names
#   in its targets): those of net-snmp 5.9.5.2 (aZ, 15.12.2026 11:16: «обновитв нашем порте
#   до последней версии»; UCD-DISKIO-MIB.txt for the diskIOLA5 of the targets of MRTG, 11:35).
#   UCD-DISKIO-MIB imports ucdExperimental of UCD-SNMP-MIB: LoadMIBs names UCD-SNMP-MIB.txt
#   first, else SNMP_util of MRTG 2.17.10 resolves none of the diskIO names ("prefix
#   ucdExperimental unknown, load the parent MIB first"). The archive has UCD-SNMP-MIB of
#   22.11.2006 (LAST-UPDATED 200611220000Z, 46150 bytes) and no UCD-DISKIO-MIB; net-snmp
#   5.9.5.2 has UCD-SNMP-MIB of 21.08.2020 (202008210000Z, 53419 bytes, as in its master),
#   with 17 names more and none changed: the 64-bit memory objects memTotalSwapX ...
#   memCachedX (2016), memSysAvail (2020), ssCpuNumCpus (2014), ssCpuRawSteal, ssCpuRawGuest
#   and ssCpuRawGuestNice (2011), the agent OIDs aix, macosx and dragonfly (the names of the
#   old file have the same OIDs in SNMP_util of MRTG 2.17.10), and UCD-DISKIO-MIB of
#   04.04.2016 (201604040000Z, 4965 bytes). UCD-SNMP-MIB takes HCNUM-TC (CounterBasedGauge64),
#   which only a MIB compiler needs (smilint, the tools of net-snmp, which have it), not MRTG.
#   Out of the distfile of net-snmp, that of the official net-mgmt/net-snmp: NETSNMP_VERSION
#   below follows the version of that port at the pin of tools/build.sh, the same file, the
#   sites of its official Makefile (SF/net-snmp/net-snmp/<version> and ZI, the group netsnmp
#   here) and its two lines of distinfo (net-mgmt/net-snmp of this tree, which fetched the same
#   file, left it on 15.12.2026: MOVED).
#   The archive of bsnmp-ucd alone is extracted (EXTRACT_ONLY), of that of net-snmp only the
#   MIBs (NETSNMP_MIBS, with HOST-RESOURCES-MIB.txt below) and COPYING (post-extract).
#   The official package net-snmp installs files of those paths, the three files of the
#   packages in common, so they conflict (CONFLICTS_INSTALL below; aZ, 15.12.2026 10:23:
#   «выходит что эти файлы по дефолту не ложили потому чтобы не иметь конфликтов с net-snmp
#   портом»): one or the other on a server, which can have that package; Nagios moves to
#   bsnmpd too (aZ, 15.12.2026 10:29: «nagios тоже переведем на bsnmp»), and net-mgmt/net-snmp
#   of this tree left it (aZ, 15.12.2026 14:42; MOVED);
# - share/snmp/mibs/HOST-RESOURCES-MIB.txt, the MIB of the module hostres of bsnmpd of the
#   base system (which installs BEGEMOT-HOSTRES-MIB.txt alone), for hrProcessorLoad.<index>
#   and hrSystemProcesses.0 in the targets of MRTG (mrtg-hostcfg of net-mgmt/mrtg writes
#   LoadMIBs of UCD-SNMP-MIB.txt, UCD-DISKIO-MIB.txt and HOST-RESOURCES-MIB.txt; the last
#   imports none of the others, and SNMP_util knows mib-2 by itself; HOST-RESOURCES-TYPES,
#   the OIDs of the values of hrDeviceType and hrFSType, is not needed for those names and
#   not installed): the newest text (aZ, 15.12.2026 12:47: «да, только максимально новый
#   файл бери»), that of net-snmp 5.9.5.2, byte for byte that of its master (b5c3f20c), the
#   module of RFC 2790 (LAST-UPDATED and REVISION 200003060000Z, REVISION 9910202200Z of RFC
#   1514 before it), the text of the RFC but for its page breaks, indent and blank lines
#   (diff -w -B empty, jail.yml run 49534145800). RFC 2790 is obsoleted and updated by none
#   and has no errata (rfc-editor.org, 15.12.2026), and IANA keeps no module of Host
#   Resources (its list of IANA-maintained MIBs). mrtg 2.17.10 with LoadMIBs of the three, no
#   net-snmp installed: hrProcessorLoad.<index> and hrSystemProcesses.0 by name, and without
#   HOST-RESOURCES-MIB.txt "Unknown SNMP var" (jail.yml run 49533726934);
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
#   -I path=/usr/local/share/snmp/defs/,file=ucd_tree.def. A column of a table by its name
#   with its row (bsnmpget ... diskIOLA5.1), walked by the name of its table or entry
#   (bsnmpwalk ... diskIOTable) or by its number: given alone, bsnmpwalk of 15.1 takes it as
#   its row 0 ("No Such Instance", diskIODevice[0]), with -P getnext too (jail.yml runs
#   49521999143 and 49522338859);
# - share/licenses/bsnmp-ucd/ (PKGBASE), the notices of those MIBs, always: the licence files
#   of the framework are not in the packages of this tree (DISABLE_LICENSES of
#   tools/make.conf.in), and share/licenses/<package>/ is where its packages keep the
#   licences of others (devel/php84-ioncube, the ports of the libraries, azbsd/azbsd/Makefile.lib;
#   aZ, 15.12.2026: the notice a file of its own, HOST-RESOURCES-MIB.txt byte for byte as in
#   net-snmp): IETF-MIB-LICENSE.txt (files/ here), for HOST-RESOURCES-MIB.txt, whose copy of
#   net-snmp has no notice, while RFC 2790 allows copies "provided that the above copyright
#   notice and this paragraph are included on all such copies" and the BSD License of the
#   IETF Trust asks to "retain the above copyright notice": the copyright notice of RFC 2790
#   (its section 12, Full Copyright Statement) and the BSD License of section 4.c of TLP 5,
#   verbatim (the texts of jail.yml run 49536156090; 2000 for its <insert year>), as
#   IETF-MIB-LICENSE.txt of the net-snmp of CentOS; net-snmp-COPYING, the COPYING of net-snmp
#   5.9.5.2 as it is, whose part 1 is the notice of UCD-SNMP-MIB.txt and UCD-DISKIO-MIB.txt
#   ("this permission notice appear in supporting documentation").
# The module with a patch of ours (files/patch-memX-memSysAvail-ssCpuNumCpus; aZ, 15.12.2026
# 11:20: «делай», to the objects of that UCD-SNMP-MIB which FreeBSD can give, with
# ucd_tree.def, checked in the jail): memTotalSwapX ... memCachedX (1.3.6.1.4.1.2021.4.18 to
# .26, Counter64: the values of the 32-bit objects, not cut to 32 bits), memSysAvail (.4.27,
# Counter64, kB: the free and inactive pages of the VM and the part of the ARC of ZFS above its
# minimum, kstat.zfs.misc.arcstats.size - c_min, 0 without ZFS; aZ, 15.12.2026 12:16: «давай
# D»; not the laundry queue of 11:20: its pages are dirty, anonymous ones go to swap before
# they are reused, and the MIB says "without swapping") and ssCpuNumCpus (.11.67, Integer32:
# hw.ncpu), in ucd_tree.def too, which is installed from WRKSRC, so with them; not
# ssCpuRawSteal, ssCpuRawGuest, ssCpuRawGuestNice: kern.cp_time has no such states (the
# header of the patch). Checked on FreeBSD 15.1 (jail.yml run 49521278539): 0.4.5 and 0.4.5
# with the patch built by the cc of the base with bsd.snmpmod.mk (WARNS=6, -Werror), a bsnmpd
# of the base with mibII, hostres and each; the new objects by number (Counter64, Integer)
# and by name, each 32-bit object equal to its X in one request, ssCpuNumCpus.0 = hw.ncpu,
# the 64 objects of 0.4.5 in config, memory, laTable, systemStats and version with the same
# OIDs and types (and as many rows of diskIOTable), the 11 new ones beside them; memSysAvail
# by the formula D (run 49528092384): built with -Werror, by number and by name, memAvailRealX
# + memCachedX + the ARC above c_min, and with sysctlbyname() of kstat.zfs.* failing as
# without zfs.ko (LD_PRELOAD), memAvailRealX + memCachedX, nothing logged.
# The licences, all of them (LICENSE_COMB multi): BSD2CLAUSE, the module (the notices of its
# sources; the archive has no file of a licence); MIT-CMU, UCD-SNMP-MIB.txt and
# UCD-DISKIO-MIB.txt: neither file has a notice of its own, both are MIBs of UC Davis
# (ORGANIZATION of their MODULE-IDENTITY; UCD-DISKIO-MIB derived from VEST-INTERNETT-MIB) kept
# by the net-snmp project, under part 1 of COPYING of net-snmp, "CMU/UCD copyright notice:
# (BSD like)", the CMU License of SPDX (MIT-CMU; its id Net-SNMP, the whole COPYING, is
# deprecated), not a licence the framework knows (Mk/bsd.licenses.db.mk at the pin), so named
# here, with COPYING of net-snmp 5.9.5.2 as its file; BSD3CLAUSE, HOST-RESOURCES-MIB.txt: the
# module of RFC 2790 (Copyright (C) The Internet Society (2000), its Full Copyright Statement;
# the copy of net-snmp has no notice, part 11 of its COPYING is for code of 2013), a Code
# Component of an IETF document (MIB modules are on the list of the IETF Trust), which the
# IETF Trust licenses under the Revised BSD License (section 4.c of its Legal Provisions, TLP
# 5; the Internet Society gave the Trust its rights in the RFCs before it, licensed on the
# same terms), its file files/IETF-MIB-LICENSE.txt. LICENSE on the command line of make
# (.MAKEFLAGS), which the LICENSE= of the official Makefile does not replace. The builds of
# this tree have DISABLE_LICENSES (tools/make.conf.in): the package gets LICENSE and
# LICENSE_COMB in its manifest (licenses, licenselogic), the rest serves the framework of the
# licences where it is on; the notices of the MIBs are in the package anyway (above).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net-mgmt/bsnmp-ucd

EXTRA_PATCHES=	${.CURDIR}/files/patch-memX-memSysAvail-ssCpuNumCpus

NETSNMP_VERSION=	5.9.5.2
NETSNMP_DISTFILE=	net-snmp-${NETSNMP_VERSION}.tar.gz
NETSNMP_MIBS=	UCD-SNMP-MIB.txt UCD-DISKIO-MIB.txt HOST-RESOURCES-MIB.txt
MASTER_SITES=	SF/net-snmp/net-snmp/${NETSNMP_VERSION}:netsnmp ZI:netsnmp
DISTFILES=	${NETSNMP_DISTFILE}:netsnmp
EXTRACT_ONLY=	${_DISTFILES:N${NETSNMP_DISTFILE}}
DISTINFO_FILE=	${.CURDIR}/distinfo

.MAKEFLAGS:	LICENSE="BSD2CLAUSE MIT-CMU BSD3CLAUSE"
LICENSE_COMB=	multi
LICENSE_NAME_MIT-CMU=	CMU License (part 1 of COPYING of net-snmp: the CMU/UCD notice)
LICENSE_FILE_MIT-CMU=	${WRKDIR}/net-snmp-${NETSNMP_VERSION}/COPYING
LICENSE_PERMS_MIT-CMU=	dist-mirror dist-sell pkg-mirror pkg-sell auto-accept
LICENSE_DISTFILES_BSD2CLAUSE=	${EXTRACT_ONLY}
LICENSE_DISTFILES_MIT-CMU=	${NETSNMP_DISTFILE}
LICENSE_FILE_BSD3CLAUSE=	${.CURDIR}/files/IETF-MIB-LICENSE.txt
LICENSE_DISTFILES_BSD3CLAUSE=	${NETSNMP_DISTFILE}

CONFLICTS_INSTALL=	net-snmp # the official package: share/snmp/mibs/UCD-SNMP-MIB.txt, UCD-DISKIO-MIB.txt, HOST-RESOURCES-MIB.txt

PLIST_FILES+=	share/snmp/defs/ucd_tree.def ${NETSNMP_MIBS:S|^|share/snmp/mibs/|} \
		share/licenses/${PKGBASE}/IETF-MIB-LICENSE.txt share/licenses/${PKGBASE}/net-snmp-COPYING

post-extract:
	${TAR} -xf ${_DISTDIR}/${NETSNMP_DISTFILE} -C ${WRKDIR} --no-same-owner --no-same-permissions \
		${NETSNMP_MIBS:S|^|net-snmp-${NETSNMP_VERSION}/mibs/|} net-snmp-${NETSNMP_VERSION}/COPYING

post-install:
	@${MKDIR} ${STAGEDIR}${PREFIX}/share/snmp/defs ${STAGEDIR}${PREFIX}/share/snmp/mibs \
		${STAGEDIR}${PREFIX}/share/licenses/${PKGBASE}
	${INSTALL_DATA} ${WRKSRC}/ucd_tree.def ${STAGEDIR}${PREFIX}/share/snmp/defs
	${INSTALL_DATA} ${NETSNMP_MIBS:S|^|${WRKDIR}/net-snmp-${NETSNMP_VERSION}/mibs/|} \
		${STAGEDIR}${PREFIX}/share/snmp/mibs
	${INSTALL_DATA} ${.CURDIR}/files/IETF-MIB-LICENSE.txt ${STAGEDIR}${PREFIX}/share/licenses/${PKGBASE}
	${INSTALL_DATA} ${WRKDIR}/net-snmp-${NETSNMP_VERSION}/COPYING \
		${STAGEDIR}${PREFIX}/share/licenses/${PKGBASE}/net-snmp-COPYING

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
