# sysutils/cpu-microcode-intel of azsupport/ports: the official port as it is
# (Mk/azbsd-official.mk), the microcode updates of Intel CPUs (aZ,
# 15.11.2026): /boot/firmware/intel-ucode.bin and the split files of cpucontrol(8)
# (SPLIT, its default), with RC: the rc.d script of sysutils/cpu-microcode-rc as a
# dependency, as cpu-microcode-amd has it always (aZ, 15.11.2026: «пусть будет
# зависимостью у обоих интел и амд»).
# The version of the package: the official one with its date as YYMMDD, 20261110 is 261110
# (AZBSD_DATE_VERSION, Mk/azbsd-official.mk; aZ, 07.12.2026: a lower version for
# pkg, so pkg install -f once where it is installed).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	sysutils/cpu-microcode-intel
AZBSD_DATE_VERSION=	yes
OPTIONS_SLAVE=	RC
# the message of the official port, with the line of aZsupport.com: pkg-message here
# (identical but for that line)
PKGMESSAGE=	${.CURDIR}/pkg-message

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
