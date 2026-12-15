# net-mgmt/bsnmp-ucd of azsupport/ports: the official port (Mk/azbsd-official.mk), a
# module of bsnmpd(1) of the base system, the agent that MRTG polls (aZ, 14.12.2026: MRTG
# on bsnmpd, nothing of net-snmp). With two files of its archive that the official port
# leaves out, in the places its author meant for them (aZ, 15.12.2026 10:28: «сделай путь
# который задумывался и конфликт портов сделай»): its Makefile (lines 19-24 of 0.4.5, since
# trociny/bsnmp-ucd 4f91775 of 11.10.2013) installs them only with INSTALL_DEFS and
# INSTALL_BMIBS, as the DEFS and BMIBS of bsd.snmpmod.mk, which puts them into
# ${SHAREDIR}/snmp/defs and ${SHAREDIR}/snmp/mibs (share/mk/bsd.snmpmod.mk of the base system,
# lines 24-32), beside the definitions and MIBs of the modules of the base system; the
# MAKE_ARGS= of the official Makefile is an assignment, so they are installed here, under
# PREFIX:
# - share/snmp/mibs/UCD-SNMP-MIB.txt, the text of UCD-SNMP-MIB, for the LoadMIBs of MRTG
#   (memTotalReal.0 and the other names of 1.3.6.1.4.1.2021 in its targets). net-snmp
#   installs a file of that path, the one file of the two packages in common, so they
#   conflict (CONFLICTS_INSTALL here and in net-mgmt/net-snmp of this tree; aZ, 15.12.2026
#   10:23: «выходит что эти файлы по дефолту не ложили потому чтобы не иметь конфликтов с
#   net-snmp портом»): net-snmp stays in the tree for Nagios (aZ, 14.12.2026 18:47) until
#   Nagios too moves to bsnmpd (aZ, 15.12.2026 10:29: «nagios тоже переведем на bsnmp»);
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
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net-mgmt/bsnmp-ucd

CONFLICTS_INSTALL=	net-snmp # share/snmp/mibs/UCD-SNMP-MIB.txt

PLIST_FILES+=	share/snmp/defs/ucd_tree.def share/snmp/mibs/UCD-SNMP-MIB.txt

post-install:
	@${MKDIR} ${STAGEDIR}${PREFIX}/share/snmp/defs ${STAGEDIR}${PREFIX}/share/snmp/mibs
	${INSTALL_DATA} ${WRKSRC}/ucd_tree.def ${STAGEDIR}${PREFIX}/share/snmp/defs
	${INSTALL_DATA} ${WRKSRC}/UCD-SNMP-MIB.txt ${STAGEDIR}${PREFIX}/share/snmp/mibs

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
