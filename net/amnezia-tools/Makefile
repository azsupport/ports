# net/amnezia-tools of azsupport/ports: the official port as it is
# (Mk/azbsd-official.mk), awg and awg-quick of AmneziaWG (WireGuard with its
# anti-detection) and its rc.d script amnezia (aZ, 19.11.2026), on the kernel module
# if_amn of net/amnezia-kmod: awg-quick makes the interface with ifconfig amn create,
# and only without the module (or with UserLand = true) runs amneziawg-go, which azbsd
# does not have (aZ, 19.11.2026: with the module it is not needed). awg-quick is a
# script of bash (shells/bash); its bash completion files as in the official port.
# The version of the package: the official one with its date as YYMMDD, 3.1.20260812 is 3.1.260812
# (AZBSD_DATE_VERSION, Mk/azbsd-official.mk; aZ, 07.12.2026: a lower version for
# pkg, so pkg install -f once where it is installed).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net/amnezia-tools
AZBSD_DATE_VERSION=	yes
# the rc.d script amnezia of the official port, with the line of aZsupport.com: files/
# here (identical but for that line); the patches stay those of the official port
# (PATCHDIR)
FILESDIR=	${.CURDIR}/files

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
