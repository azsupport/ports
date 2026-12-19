# emulators/virtualbox72-additions of azsupport/ports (emulators/virtualbox-ose-additions-72
# until 07.12.2026: the directory with the name of the package, aZ): the official
# emulators/virtualbox-ose-additions-72 as it is (Mk/azbsd-official.mk), the Guest
# Additions of VirtualBox 7.2 for a FreeBSD guest (aZ, 20.11.2026), in the flavor nox11
# only (the package virtualbox72-additions):
# the kernel modules vboxguest and vboxvfs (the shared folders, mount_vboxvfs),
# VBoxService (the time of the guest, the guest properties, the memory balloon),
# VBoxControl, pam_vbox and the rc.d scripts vboxguest and vboxservice; no X11, DBUS
# and DEBUG (the options the flavor nox11 leaves out). Its kernel modules are built
# against the sources of the kernel of the release of the build, as net/amnezia-kmod
# (tools/build.sh: gitup of releng/15.1 into /usr/src). The patches are those of the
# official emulators/virtualbox-ose-72: its Makefile takes them from
# ${.CURDIR}/../virtualbox-ose-72/files, which here is a directory of this tree (there is
# none), so PATCHDIR is given on the command line of make (.MAKEFLAGS), which the
# assignment of the official Makefile does not replace.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

# The package virtualbox72-additions (aZ, 21.11.2026: the name with the version, as
# php84): PKGBASE and PKGNAME as in emulators/virtualbox72; it conflicts with
# the official virtualbox-ose-additions* (the same files).
PKGBASE=	virtualbox72-additions
.MAKEFLAGS:	PKGNAME=virtualbox72-additions-$${PKGVERSION} CONFLICTS_INSTALL=virtualbox-ose-additions*

FLAVOR=		nox11
AZBSD_OFFICIAL=	emulators/virtualbox-ose-additions-72
.MAKEFLAGS:	PATCHDIR=${PORTSDIR:U/usr/ports}/emulators/virtualbox-ose-72/files
# the rc.d scripts vboxguest and vboxservice and the message of the official port, with
# the line of aZsupport.com: files/ and pkg-message here (identical but for that line);
# its files/vboxvideo.conf no build of it installs
FILESDIR=	${.CURDIR}/files
PKGMESSAGE=	${.CURDIR}/pkg-message

# 7.2.24 before the pin: the version and distinfo of the official port at b91962fbd5 (2026-12-18); a pin at or after that
# commit brings them by itself, then these lines go
.MAKEFLAGS:	DISTVERSION=7.2.24
DISTINFO_FILE=	${.CURDIR}/distinfo
.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
