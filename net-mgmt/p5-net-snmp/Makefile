# net-mgmt/p5-net-snmp of azsupport/ports, the package p5-net-snmp: the official net-mgmt/p5-Net-SNMP of the pinned
# commit (its Makefile, distinfo, pkg-plist and pkg-descr), Net::SNMP 6.0.1, SNMP in pure Perl with SNMPv3 (USM:
# HMAC-MD5 and HMAC-SHA1 by Digest::HMAC, Digest::MD5 and Digest::SHA1; DES by Crypt::DES; AES by Crypt::Rijndael,
# which it loads when a session asks for AES), for the SNMPv3 of net-mgmt/mrtg against bsnmpd of the base system (aZ,
# 16.12.2026 21:55: «включаем»; mrtg/research/261216-snmpv3.md of azsupport/azsupport), on the perl5 of this tree. In
# lower case, as the ports of this tree (aZ, 08.12.2026 17:56 and 18:05, 17.12.2026 00:34), and a copy, not the
# official Makefile included (Mk/azbsd-official.mk): that names its dependencies at the official origins in capitals,
# ports of the official tree, and ours are security/p5-crypt-des, p5-digest-sha1 and p5-digest-hmac; with them
# security/p5-crypt-rijndael, the AES of Net::SNMP, which the official port does not name. AZBSD_TWIN: the official
# port, for the tools of the facts and of the reviews (its version, its commits); nothing of the build reads it.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	Net-SNMP
PORTVERSION=	6.0.1
DISTVERSIONPREFIX=	v
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	net-mgmt perl5
MASTER_SITES=	CPAN
MASTER_SITE_SUBDIR=	CPAN:DTOWN
PKGNAMEPREFIX=	p5-

MAINTAINER=	github@azsupport.com
COMMENT=	Object oriented interface to SNMP
WWW=		https://metacpan.org/release/Net-SNMP \
		https://github.com/azsupport/ports

LICENSE=	ART10 GPLv1+
LICENSE_COMB=	dual
LICENSE_FILE=	${WRKSRC}/LICENSE

BUILD_DEPENDS=	${RUN_DEPENDS}
RUN_DEPENDS=	p5-crypt-des>=0:security/p5-crypt-des \
		p5-digest-sha1>=0:security/p5-digest-sha1 \
		p5-digest-hmac>=0:security/p5-digest-hmac \
		p5-crypt-rijndael>=0:security/p5-crypt-rijndael

USES=		perl5
USE_PERL5=	configure
CONFLICTS=	p5-Net-SNMP3
CONFLICTS_INSTALL=	p5-Net-SNMP
NO_ARCH=	yes

# the package p5-net-snmp: PKGBASE, and PKGNAME on the command line of make (.MAKEFLAGS), as the PKGNAME= of
# bsd.port.mk would replace it (as emulators/virtualbox72); PORTNAME stays Net-SNMP: the distfile, the work directory
# and the files are those of the official port
PKGBASE=	p5-net-snmp
.MAKEFLAGS:	PKGNAME=p5-net-snmp-$${PKGVERSION}
AZBSD_TWIN=	net-mgmt/p5-Net-SNMP

.include <bsd.port.mk>
