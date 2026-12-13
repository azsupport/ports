# devel/boost-all/common.mk of azsupport/ports: the common.mk of the official devel/boost-all, which
# the official Makefile of devel/boost-libs includes by ${.CURDIR:H} (devel/boost-libs of this tree,
# Mk/azbsd-official.mk), with the distinfo of the official boost-all (it names it by ${.CURDIR}).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

.include "${PORTSDIR:U/usr/ports}/devel/boost-all/common.mk"
DISTINFO_FILE=	${PORTSDIR:U/usr/ports}/devel/boost-all/distinfo
