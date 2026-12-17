# security/p5-digest-sha1 of azsupport/ports: the official security/p5-Digest-SHA1 (Mk/azbsd-official.mk),
# Digest::SHA1 2.13, SHA-1 in XS, the HMAC-SHA1 and the keys of SNMPv3 in net-mgmt/p5-net-snmp (aZ, 16.12.2026 21:55:
# SNMPv3 for net-mgmt/mrtg), on the perl5 of this tree. In lower case, as the ports of this tree (aZ, 08.12.2026 17:56
# and 18:05, 17.12.2026 00:34): the package p5-digest-sha1, PKGBASE and PKGNAME on the command line of make
# (.MAKEFLAGS), as the PKGNAME= of bsd.port.mk would replace it (as emulators/virtualbox72); PORTNAME stays that of
# the official port: the distfile, the work directory and the files are its; CONFLICTS_INSTALL its package of the same
# files, p5-Digest-SHA1. Its SHA1.so linked with -z relro and -z now, as every shared object of this tree:
# Mk/Uses/perl5.mk gives Makefile.PL the CC, CFLAGS and LD of the build, and MakeMaker links the module with the
# lddlflags of the Config of perl5 alone, which take no LDFLAGS of the framework (the post-install of the official
# port strips it).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PKGBASE=	p5-digest-sha1
.MAKEFLAGS:	PKGNAME=p5-digest-sha1-$${PKGVERSION}
CONFLICTS_INSTALL=	p5-Digest-SHA1

AZBSD_OFFICIAL=	security/p5-Digest-SHA1

# defined before the official Makefile, so that bsd.port.mk runs it after do-configure of Mk/Uses/perl5.mk
post-configure:
	${REINPLACE_CMD} -e '/^LDDLFLAGS = / s/$$/ -Wl,-z,relro -Wl,-z,now/' ${WRKSRC}/Makefile

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
