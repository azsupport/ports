# emulators/virtualbox72-kmod of azsupport/ports (emulators/virtualbox-ose-kmod-72 until
# 07.12.2026: the directory with the name of the package, aZ): the official
# emulators/virtualbox-ose-kmod-72 as it is (Mk/azbsd-official.mk), the kernel modules of
# VirtualBox 7.2 (vboxdrv, vboxnetflt, vboxnetadp) and the rc.d script vboxnet for
# emulators/virtualbox72 (aZ,
# 20.11.2026), with VIMAGE (vboxnetflt for a kernel with VIMAGE: GENERIC and the
# kernel az.st of aZ have it), without DEBUG and INVARIANTS (neither kernel has
# INVARIANTS). Built against the sources of the kernel of the release of the build, as
# net/amnezia-kmod (tools/build.sh: gitup of releng/15.1 into /usr/src): one build for
# GENERIC and az.st; a new release of FreeBSD, a new build. The patches are those of
# the official emulators/virtualbox-ose-72: its Makefile takes them from
# ${.CURDIR}/../virtualbox-ose-72/files, which here is a directory of this tree (there is
# none), so PATCHDIR is given on the command line of make (.MAKEFLAGS), which the
# assignment of the official Makefile does not replace.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

# The package virtualbox72-kmod (aZ, 21.11.2026: the name with the version, as
# php84): PKGBASE and PKGNAME as in emulators/virtualbox72; it conflicts with
# the official virtualbox-ose-kmod* (the same kernel modules).
PKGBASE=	virtualbox72-kmod
.MAKEFLAGS:	PKGNAME=virtualbox72-kmod-$${PKGVERSION} CONFLICTS_INSTALL=virtualbox-ose-kmod*

AZBSD_OFFICIAL=	emulators/virtualbox-ose-kmod-72
OPTIONS_SLAVE=	VIMAGE
OPTIONS_EXCLUDE=	DEBUG INVARIANTS
.MAKEFLAGS:	PATCHDIR=${PORTSDIR:U/usr/ports}/emulators/virtualbox-ose-72/files
# the rc.d script vboxnet and the message of the official port, with the line of
# aZsupport.com: files/ here (identical but for that line)
FILESDIR=	${.CURDIR}/files

# 7.2.24 before the pin: the version and distinfo of the official port at b91962fbd5 (2026-12-18); a pin at or after that
# commit brings them by itself, then these lines go
.MAKEFLAGS:	DISTVERSION=7.2.24
DISTINFO_FILE=	${.CURDIR}/distinfo
.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
