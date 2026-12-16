# security/p5-crypt-des of azsupport/ports: the official security/p5-Crypt-DES (Mk/azbsd-official.mk), Crypt::DES
# 2.07, DES in XS, the privacy DES of SNMPv3 in net-mgmt/p5-net-snmp, which loads it whatever the privacy of a session
# (the DES of bsnmpd does not work with the OpenSSL 3 of the base system: AES is what MRTG takes; aZ, 16.12.2026
# 21:55: SNMPv3 for net-mgmt/mrtg), on the perl5 of this tree. In lower case, as the ports of this tree (aZ,
# 08.12.2026 17:56 and 18:05, 17.12.2026 00:34): the package p5-crypt-des, PKGBASE and PKGNAME on the command line of
# make (.MAKEFLAGS), as the PKGNAME= of bsd.port.mk would replace it (as emulators/virtualbox72); PORTNAME stays that
# of the official port: the distfile, the work directory and the files are its; CONFLICTS_INSTALL its package of the
# same files, p5-Crypt-DES. Its DES.so linked with -z relro and -z now, as every shared object of this tree:
# Mk/Uses/perl5.mk gives Makefile.PL the CC, CFLAGS and LD of the build, and MakeMaker links the module with the
# lddlflags of the Config of perl5 alone, which take no LDFLAGS of the framework (the post-install of the official
# port strips it). With the prototypes of upstream 19dd1d0 (files/patch-_des.h, in Crypt-DES 2.08): clang23 and gcc16
# refuse the calls of DES.xs without them.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PKGBASE=	p5-crypt-des
.MAKEFLAGS:	PKGNAME=p5-crypt-des-$${PKGVERSION}
CONFLICTS_INSTALL=	p5-Crypt-DES

AZBSD_OFFICIAL=	security/p5-Crypt-DES
# the prototypes of the functions of _des.c (upstream 19dd1d0, Crypt-DES 2.08): clang23 and gcc16 refuse the calls of
# DES.xs without them (no implicit declaration in C99 and later; jail.yml 49933632192 of azsupport/ports)
EXTRA_PATCHES=	${.CURDIR}/files/patch-_des.h

# defined before the official Makefile, so that bsd.port.mk runs it after do-configure of Mk/Uses/perl5.mk
post-configure:
	${REINPLACE_CMD} -e '/^LDDLFLAGS = / s/$$/ -Wl,-z,relro -Wl,-z,now/' ${WRKSRC}/Makefile

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
