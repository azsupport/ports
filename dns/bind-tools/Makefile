# dns/bind-tools: the BIND tools of azsupport/ports in the place of the official
# dns/bind-tools (aZ, 10.11.2026): delv, dig, host, nslookup, nsupdate, mdig and the
# DNSSEC tools of BIND 9.20. As the official one, a slave of dns/bind920 (its
# BIND_TOOLS_SLAVE part: the options, the libraries of our ports, the version);
# aZ's options there: IDN (libidn2 of azbsd) on, DNSTAP, FIXED_RRSET and LARGE_FILE
# off, no GSSAPI.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

MASTERDIR=	${.CURDIR}/../bind920

PLIST=		${.CURDIR}/pkg-plist
DESCR=		${.CURDIR}/pkg-descr

BIND_TOOLS_SLAVE=	yes

PORTSCOUT=	ignore:1

.include "${MASTERDIR}/Makefile"
