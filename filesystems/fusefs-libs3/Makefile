# filesystems/fusefs-libs3 of azsupport/ports: the official port as it is
# (Mk/azsupport-official.mk), libfuse 3 (aZ, 15.11.2026) for sshfs of
# filesystems/sshfs.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZSUPPORT_OFFICIAL=	filesystems/fusefs-libs3
# the message of the official port, with the line of aZsupport.com: pkg-message here
# (identical but for that line); a file of run time only, not in the hash of the ports
# that need this one to build (filesystems/sshfs; tools/build.sh)
PKGMESSAGE=	${.CURDIR}/pkg-message
AZSUPPORT_HASH_NOT_FOR_DEPENDENTS=	${.CURDIR}/pkg-message

.include "${.CURDIR:H:H}/Mk/azsupport-official.mk"
