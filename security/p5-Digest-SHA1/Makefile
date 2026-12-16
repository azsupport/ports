# security/p5-Digest-SHA1 of azsupport/ports: the official port (Mk/azbsd-official.mk), Digest::SHA1 2.13, SHA-1 in
# XS, the HMAC-SHA1 and the keys of SNMPv3 in net-mgmt/p5-Net-SNMP (aZ, 16.12.2026 21:55: SNMPv3 for
# net-mgmt/mrtg), on the perl5 of this tree. Its SHA1.so linked with -z relro and -z now, as every shared object of
# this tree: Mk/Uses/perl5.mk gives Makefile.PL the CC, CFLAGS and LD of the build, and MakeMaker links the module
# with the lddlflags of the Config of perl5 alone, which take no LDFLAGS of the framework (the post-install of the
# official port strips it).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	security/p5-Digest-SHA1

# defined before the official Makefile, so that bsd.port.mk runs it after do-configure of Mk/Uses/perl5.mk
post-configure:
	${REINPLACE_CMD} -e '/^LDDLFLAGS = / s/$$/ -Wl,-z,relro -Wl,-z,now/' ${WRKSRC}/Makefile

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
