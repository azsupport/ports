# security/p5-crypt-rijndael of azsupport/ports: the official security/p5-Crypt-Rijndael (Mk/azbsd-official.mk),
# Crypt::Rijndael 1.16, AES in XS, the privacy AES-128 (CFB) of SNMPv3 in net-mgmt/p5-net-snmp, which loads it when a
# session asks for AES and whose official port does not name it (aZ, 16.12.2026 21:55: SNMPv3 for net-mgmt/mrtg;
# AES-128 and HMAC-SHA1 are what bsnmpd of the base system and MRTG share), on the perl5 of this tree. In lower case,
# as the ports of this tree (aZ, 08.12.2026 17:56 and 18:05, 17.12.2026 00:34): the package p5-crypt-rijndael, PKGBASE
# and PKGNAME on the command line of make (.MAKEFLAGS), as the PKGNAME= of bsd.port.mk would replace it (as
# emulators/virtualbox72); PORTNAME stays that of the official port: the distfile, the work directory and the files
# are its; CONFLICTS_INSTALL its package of the same files, p5-Crypt-Rijndael. Its Rijndael.so linked with -z relro
# and -z now, as every shared object of this tree: Mk/Uses/perl5.mk gives Makefile.PL the CC, CFLAGS and LD of the
# build, and MakeMaker links the module with the lddlflags of the Config of perl5 alone, which take no LDFLAGS of the
# framework; and stripped, which the official port does not do (tools/strip-elf.sh).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PKGBASE=	p5-crypt-rijndael
.MAKEFLAGS:	PKGNAME=p5-crypt-rijndael-$${PKGVERSION}
CONFLICTS_INSTALL=	p5-Crypt-Rijndael

AZBSD_OFFICIAL=	security/p5-Crypt-Rijndael

# defined before the official Makefile, so that bsd.port.mk runs them after do-configure of Mk/Uses/perl5.mk and in
# the stage
post-configure:
	${REINPLACE_CMD} -e '/^LDDLFLAGS = / s/$$/ -Wl,-z,relro -Wl,-z,now/' ${WRKSRC}/Makefile

post-stage:
	@${SETENV} STRIP_CMD="${STRIP_CMD}" ${SH} ${.CURDIR:H:H}/tools/strip-elf.sh ${STAGEDIR}${PREFIX}

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
