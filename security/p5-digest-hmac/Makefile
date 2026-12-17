# security/p5-digest-hmac of azsupport/ports: the official security/p5-Digest-HMAC (Mk/azbsd-official.mk),
# Digest::HMAC 1.05 in pure Perl (HMAC-MD5 and HMAC-SHA1 over Digest::MD5 of the core and Digest::SHA1), the
# authentication of SNMPv3 in net-mgmt/p5-net-snmp (aZ, 16.12.2026 21:55: SNMPv3 for net-mgmt/mrtg), on the perl5 of
# this tree. In lower case, as the ports of this tree (aZ, 08.12.2026 17:56 and 18:05, 17.12.2026 00:34): the package
# p5-digest-hmac, PKGBASE and PKGNAME on the command line of make (.MAKEFLAGS), as the PKGNAME= of bsd.port.mk would
# replace it (as emulators/virtualbox72); PORTNAME stays that of the official port: the distfile, the work directory
# and the files are its; CONFLICTS_INSTALL its package of the same files, p5-Digest-HMAC.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PKGBASE=	p5-digest-hmac
.MAKEFLAGS:	PKGNAME=p5-digest-hmac-$${PKGVERSION}
CONFLICTS_INSTALL=	p5-Digest-HMAC

AZBSD_OFFICIAL=	security/p5-Digest-HMAC

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
