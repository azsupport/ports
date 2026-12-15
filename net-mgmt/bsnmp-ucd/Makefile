# net-mgmt/bsnmp-ucd of azsupport/ports: the official port (Mk/azbsd-official.mk), a
# module of bsnmpd(1) of the base system, the agent that MRTG polls (aZ, 14.12.2026: MRTG
# on bsnmpd, nothing of net-snmp). With two files of its archive that the official port
# leaves out (its Makefile installs them only with INSTALL_DEFS and INSTALL_BMIBS, into
# the snmp/defs and snmp/mibs of /usr/share; the MAKE_ARGS= of the official Makefile is an
# assignment, so they are installed here):
# - share/bsnmp-ucd/UCD-SNMP-MIB.txt, the text of UCD-SNMP-MIB, for the LoadMIBs of MRTG
#   (memTotalReal.0 and the other names of 1.3.6.1.4.1.2021 in its targets): in the directory
#   of the package, not in share/snmp/mibs, where net-snmp installs a file of that name
#   (net-snmp stays in the tree for Nagios, aZ 14.12.2026 18:47: both packages on one server);
# - share/snmp/defs/ucd_tree.def, the tree of the module, for -i of bsnmpget and bsnmpwalk
#   (the same names in their requests and output): in the directory of definitions that
#   bsnmptools search themselves, /usr/share/snmp/defs and /usr/local/share/snmp/defs (paths[]
#   of usr.sbin/bsnmpd/tools/libbsnmptools/bsnmpimport.c, for the #include of a .def file),
#   where net-snmp installs nothing (aZ, 15.12.2026 10:23: «выходит что эти файлы по дефолту
#   не ложили потому чтобы не иметь конфликтов с net-snmp портом. Раз в дефолтном пути нет
#   «-» то и наш патч не нужен. Возращай файл в дефолтное место»). By its absolute path:
#     bsnmpwalk -i /usr/local/share/snmp/defs/ucd_tree.def -s public@host memory
#   a bare -i ucd_tree.def is looked up in /usr/share/snmp/defs alone (parse_flist of
#   bsnmptools.c puts SNMP_DEFS_DIR, "/usr/share/snmp/defs/" of bsnmptools.h, before a name
#   that begins with a letter); -I joins path and file as they are, so its path ends in "/":
#   -I path=/usr/local/share/snmp/defs/,file=ucd_tree.def.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net-mgmt/bsnmp-ucd

PLIST_FILES+=	%%DATADIR%%/UCD-SNMP-MIB.txt share/snmp/defs/ucd_tree.def

post-install:
	@${MKDIR} ${STAGEDIR}${DATADIR} ${STAGEDIR}${PREFIX}/share/snmp/defs
	${INSTALL_DATA} ${WRKSRC}/UCD-SNMP-MIB.txt ${STAGEDIR}${DATADIR}
	${INSTALL_DATA} ${WRKSRC}/ucd_tree.def ${STAGEDIR}${PREFIX}/share/snmp/defs

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
