# Mk/azsupport-official.mk: an official port built as it is, as a port of this tree
# (aZ, 10.11.2026: the utilities of the servers in the repository azsupport, without
# building PHP again). The port of this tree has the origin of the official one
# and a Makefile with the origin, the options it changes and this file:
#
#   AZSUPPORT_OFFICIAL=	archivers/unzip
#   OPTIONS_SLAVE=	ICONV		(on, out of the dialog)
#   OPTIONS_EXCLUDE=	NLS		(off)
#   .include "${.CURDIR:H:H}/Mk/azsupport-official.mk"
#
# The rest is the official port at the pinned commit of tools/build.sh: its
# Makefile (included below), and as MASTERDIR its distinfo, files/ (the patches),
# pkg-plist and pkg-descr; the options are those of the make.conf of the build
# (tools/make.conf.in) with the changes of the port's Makefile. Its revision is
# that of the build (AZSUPPORT_STAMP), as for every port of this tree (each build an
# upgrade for pkg, also over the official package of the same version): a
# variable of the command line (.MAKEFLAGS), which the PORTREVISION= of the
# official Makefile does not replace.
#
# The version of the package in the format of this tree when the official one has a date (aZ,
# 07.12.2026: the dates as YYMMDD, «поменяй чтобы привести все к одному формату»): with
# AZSUPPORT_DATE_VERSION=yes in the port's Makefile, PKGVERSION is the official PORTVERSION with its
# date as YYMMDD - 20261110 is 261110, 1.20120905 is 1.120905, 3.1.20260812 is 3.1.260812,
# 2026.11.20 is 261120 - and the revision and epoch of the framework (_SUF1, _SUF2 of bsd.port.mk),
# a variable of the command line too, expanded when it is used ($$), so that it follows the official
# version at each commit of the official tree. PORTVERSION, DISTVERSION, the distfiles and WRKSRC
# stay the official ones: a PORTVERSION of ours beside the DISTVERSION of an official port is a
# DEV_ERROR of bsd.port.mk, and USES=python names the wheel and the egg-info by them.
#
# The azsupport_hash of the port (tools/build.sh): its Makefile and this file, the
# official files by the commit of the official tree. Only these ports read this
# file: a change of it builds them again, nothing else.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

MASTERDIR=	${PORTSDIR:U/usr/ports}/${AZSUPPORT_OFFICIAL}
.MAKEFLAGS:	PORTREVISION=${AZSUPPORT_STAMP:U0}
.if defined(AZSUPPORT_DATE_VERSION)
.MAKEFLAGS:	PKGVERSION=$${PORTVERSION:C/[-_,]/./g:C/^(19|20)([0-9][0-9])\\.([01][0-9])\\.([0-3][0-9])/\\2\\3\\4/:C/(^|\\.)(19|20)([0-9][0-9][01][0-9][0-3][0-9])/\\1\\3/}$${_OS_SUFX}$${_SUF1}$${_SUF2}
.endif
.include "${MASTERDIR}/Makefile"
