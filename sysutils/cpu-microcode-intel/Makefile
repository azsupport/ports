# sysutils/cpu-microcode-intel of azsupport/ports: the official port as it is
# (Mk/azsupport-official.mk), the microcode updates of Intel CPUs (aZ,
# 15.11.2026): /boot/firmware/intel-ucode.bin and the split files of cpucontrol(8)
# (SPLIT, its default), with RC: the rc.d script of sysutils/cpu-microcode-rc as a
# dependency, as cpu-microcode-amd has it always (aZ, 15.11.2026: «пусть будет
# зависимостью у обоих интел и амд»).
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZSUPPORT_OFFICIAL=	sysutils/cpu-microcode-intel
OPTIONS_SLAVE=	RC
# the message of the official port, with the line of aZsupport.com: pkg-message here
# (identical but for that line)
PKGMESSAGE=	${.CURDIR}/pkg-message

.include "${.CURDIR:H:H}/Mk/azsupport-official.mk"
