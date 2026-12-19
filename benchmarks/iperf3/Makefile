# benchmarks/iperf3 of azsupport/ports: the official port (Mk/azbsd-official.mk), iperf3
# 3.22.1 (aZ, 08.12.2026 18:14: «добавь ещё нам порты acme.sh и iperf3»), the tool that
# measures the throughput of TCP, UDP and SCTP between two hosts, with the options of the
# official default (no STATIC: libiperf.so alone; DOCS off in the make.conf of the builds) and
# the OpenSSL of security/openssl of this tree (USES=ssl, ssl=openssl of the make.conf of the
# builds: the authentication of the users of a server, --rsa-private-key-path and
# --authorized-users-path); built by clang23, the default
# (tests/ports/compiler/ports.tsv of azsupport/azsupport: measured, jail.yml 49936101745, every
# compiler within the spread, its time that of the network stack of the kernel). files/patch-cjson-1.7.19: the cJSON iperf3 bundles (1.7.15
# with its 64-bit valueint, which a libcjson of a system has not, and no option of configure
# for another) brought to cJSON 1.7.19, the changes of iperf3 kept (aZ, 08.12.2026 20:09, on
# keeping 1.7.15 as the official port does: «не аргумент, стоит версию подтянуть?»): the fixes
# of 1.7.16 to 1.7.19 and their CVEs (CVE-2023-50471, CVE-2023-50472, CVE-2024-31755,
# CVE-2023-53154), none of which iperf3 reached; the master of iperf3 has 1.7.15 still.
# The rc.d script iperf3, which the official port has not (files/iperf3.in): the server,
# iperf3 --server, under daemon(8), as its user, never root, started again 5 s after it exits,
# its output into its log, which daemon(8) writes as root (iperf3 writes to its pipe); a port
# another process listens on refused (as net/rclone). Its user and group iperf3, uid and gid 847
# (aZ, 08.12.2026 20:08: «от 847 раз у нас нет domoticz и врядли будет»: 847 of _iperf3 in
# OpenBSD, domoticz in the UIDs and GIDs of FreeBSD), as net/3proxy and textproc/manticore:
# files/UIDs and files/GIDs, pkg-pre-install stopping the installation, before anything is
# made, when 847 is another's; a message on removal with the commands that remove them. The
# key and the users of the server (--rsa-private-key-path, --authorized-users-path), read by
# it as iperf3: root:iperf3 0640.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	benchmarks/iperf3
# files/ here: the official port has no files/; ours, the patch of cJSON among them, applied
# as EXTRA_PATCHES (the PATCHDIR of the port is the files/ of the official one)
FILESDIR=	${.CURDIR}/files
EXTRA_PATCHES=	${.CURDIR}/files/patch-cjson-1.7.19
USE_RC_SUBR=	iperf3
USERS=		iperf3
GROUPS=		iperf3
UID_FILES=	${PORTSDIR}/UIDs ${FILESDIR}/UIDs
GID_FILES=	${PORTSDIR}/GIDs ${FILESDIR}/GIDs
SUB_FILES=	pkg-message
PKGPREINSTALL=	${.CURDIR}/pkg-pre-install

# its libiperf.so stripped: libtool installs it as it was linked, INSTALL_PROGRAM strips
# bin/iperf3 alone (no debug in our packages, aZ 17.11.2026: the debug check of build-jail.yml
# 49011424802 failed the package, lib/libiperf.so.0.0.0 not stripped); defined before the
# official Makefile, which has no post-stage
post-stage:
	@${SETENV} STRIP_CMD="${STRIP_CMD}" ${SH} ${.CURDIR:H:H}/tools/strip-elf.sh ${STAGEDIR}${PREFIX}/bin ${STAGEDIR}${PREFIX}/lib

# 3.22.2 before the pin: the version and distinfo of the official port at e128f52ca2 (2026-12-19); a pin at or after that
# commit brings them by itself, then these lines go
.MAKEFLAGS:	DISTVERSION=3.22.2
DISTINFO_FILE=	${.CURDIR}/distinfo
.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
