# security/p5-Crypt-Rijndael of azsupport/ports: the official port (Mk/azbsd-official.mk), Crypt::Rijndael 1.16, AES
# in XS, the privacy AES-128 (CFB) of SNMPv3 in net-mgmt/p5-Net-SNMP, which loads it when a session asks for AES and
# whose official port does not name it: net-mgmt/mrtg takes it (aZ, 16.12.2026 21:55: SNMPv3 for net-mgmt/mrtg; AES
# and SHA-1 are what bsnmpd of the base system and MRTG share), on the perl5 of this tree. Its Rijndael.so linked
# with -z relro and -z now, as every shared object of this tree: Mk/Uses/perl5.mk gives Makefile.PL the CC, CFLAGS
# and LD of the build, and MakeMaker links the module with the lddlflags of the Config of perl5 alone, which take no
# LDFLAGS of the framework; and stripped, which the official port does not do (tools/strip-elf.sh).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	security/p5-Crypt-Rijndael

# defined before the official Makefile, so that bsd.port.mk runs them after do-configure of Mk/Uses/perl5.mk and in
# the stage
post-configure:
	${REINPLACE_CMD} -e '/^LDDLFLAGS = / s/$$/ -Wl,-z,relro -Wl,-z,now/' ${WRKSRC}/Makefile

post-stage:
	@${SETENV} STRIP_CMD="${STRIP_CMD}" ${SH} ${.CURDIR:H:H}/tools/strip-elf.sh ${STAGEDIR}${PREFIX}

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
