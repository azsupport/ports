# www/mod_fastcgi of azsupport/ports: the official port as it is (Mk/azbsd-official.mk),
# the FastCGI module of Apache 2.4 for www/apache24 of this tree (aZ, 19.11.2026: the
# PHP of the sites of a server run as FastCGI programs through suexec).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	www/mod_fastcgi

# The official port names no licence: mod_fastcgi 2.4.7.1 is under the licence of Open
# Market for FastCGI, its docs/LICENSE.TERMS (the head of mod_fastcgi.c: "See the file
# "LICENSE.TERMS" for information on usage and redistribution of this file"; OML of SPDX),
# not a licence the framework knows: its name and permissions as the official www/fcgi has
# them for the same licence (use, copy, distribution for the FastCGI specification, the
# notice included in every distribution), and that file into the package
LICENSE=	Open_Market_FastCGI_license
LICENSE_NAME=	Open Market FastCGI license
LICENSE_FILE=	${WRKSRC}/docs/LICENSE.TERMS
LICENSE_PERMS=	dist-mirror dist-sell pkg-mirror pkg-sell auto-accept

# The package apache24-mod_fastcgi (aZ, 21.11.2026: the name with the version first,
# as php84, as apache24-suexec): PKGNAMEPREFIX, which USES=apache sets to ap24- only
# when it is not set; it conflicts with the official ap24-mod_fastcgi (the same
# files).
PKGNAMEPREFIX=	apache24-
CONFLICTS_INSTALL=	ap24-mod_fastcgi

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
