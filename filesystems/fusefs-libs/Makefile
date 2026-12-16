# filesystems/fusefs-libs of azsupport/ports: the official port as it is
# (Mk/azbsd-official.mk), libfuse 2 (aZ, 15.11.2026) for rclone mount of
# net/rclone (its build with cmount). With the fix of libfuse #571 that 2.9.9 lacks
# (aZ, 16.11.2026): files/patch-lib_fuse.c (EXTRA_PATCHES, after the patches of the
# official port).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	filesystems/fusefs-libs
# and the length of sysctlbyname() of lib/mount_bsd.c a size_t, not an unsigned
# int (30.11.2026: clang 23 refuses it; the kernel wrote 8 bytes at its 4):
# files/patch-lib_mount__bsd.c-sysctl
EXTRA_PATCHES=	${.CURDIR}/files/patch-lib_fuse.c \
		${.CURDIR}/files/patch-lib_mount__bsd.c-sysctl
# the message of the official port, with the line of aZsupport.com: pkg-message here
# (identical but for that line); a file of run time only, not in the hash of the ports
# that need this one to build (net/rclone; tools/build.sh)
PKGMESSAGE=	${.CURDIR}/pkg-message
AZBSD_HASH_NOT_FOR_DEPENDENTS=	${.CURDIR}/pkg-message

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
