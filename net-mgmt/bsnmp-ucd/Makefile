# net-mgmt/bsnmp-ucd of azsupport/ports: the official port (Mk/azbsd-official.mk), a
# module of bsnmpd(1) of the base system, the agent that MRTG polls (aZ, 14.12.2026: MRTG
# on bsnmpd, nothing of net-snmp). With two files of its archive that the official port
# leaves out (its Makefile installs them only with INSTALL_DEFS and INSTALL_BMIBS, into
# the snmp/defs and snmp/mibs of /usr/share; the MAKE_ARGS= of the official Makefile is an
# assignment, so they are installed here):
# - share/bsnmp-ucd/UCD-SNMP-MIB.txt, the text of UCD-SNMP-MIB, for the LoadMIBs of MRTG
#   (memTotalReal.0 and the other names of 1.3.6.1.4.1.2021 in its targets); not in
#   share/snmp/mibs, where net-snmp installs a file of that name (net-snmp stays in the tree
#   for Nagios, aZ 14.12.2026 18:47: both packages on one server);
# - share/bsnmp-ucd/ucd_tree.def, the tree of the module, for -i of bsnmpget and bsnmpwalk
#   (the same names in their requests and output), beside UCD-SNMP-MIB.txt in the directory
#   of the package, not in share/snmp/defs, which is no directory of it (aZ, 15.12.2026 09:10:
#   «/usr/local/share/snmp/defs/ — а зачем сюда пихаешь если это папка не bsnmp-ucd?»).
#   bsnmptools takes no "-" in the path of a file, neither by -i nor by -I path= (isvalid_fchar
#   of usr.sbin/bsnmpd/tools/libbsnmptools/bsnmptools.c of the base system: letters, digits
#   but first, / _ . ~), but a file of -i that does not begin with a letter is taken as it
#   is, relative to the current directory (parse_flist), so:
#     cd /usr/local/share/bsnmp-ucd && bsnmpwalk -i ./ucd_tree.def -s public@host memory
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net-mgmt/bsnmp-ucd

PLIST_FILES+=	%%DATADIR%%/UCD-SNMP-MIB.txt %%DATADIR%%/ucd_tree.def

post-install:
	@${MKDIR} ${STAGEDIR}${DATADIR}
	${INSTALL_DATA} ${WRKSRC}/UCD-SNMP-MIB.txt ${WRKSRC}/ucd_tree.def ${STAGEDIR}${DATADIR}

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
