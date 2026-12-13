# security/ca_root_nss of azsupport/ports: the official port as it is
# (Mk/azbsd-official.mk), the root certificates of Mozilla (aZ, 15.11.2026); its
# ETCSYMLINK is not for FreeBSD 15 (OPTIONS_EXCLUDE_FreeBSD_15: certctl of the
# base system). NSS 3.134 (aZ, 19.11.2026), copied here from freebsd-ports
# b64078572ff3 ahead of the pin until then, is that of the pin of 23.11.2026
# (c833fb1acd60).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	security/ca_root_nss
# the scripts pkg-install and pkg-deinstall and the message of the official port, and
# its MAca-bundle.pl, which makes the bundle, with the line of aZsupport.com: files/
# here (identical but for that line)
FILESDIR=	${.CURDIR}/files

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
