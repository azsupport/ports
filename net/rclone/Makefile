# net/rclone of azsupport/ports: the official port as it is
# (Mk/azsupport-official.mk), rclone (aZ, 15.11.2026), with libfuse of our
# filesystems/fusefs-libs (rclone mount) and the CA store of our
# security/ca_root_nss.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZSUPPORT_OFFICIAL=	net/rclone
# built by the go of lang/go127 of this tree with the flags of the ports (Mk/Uses/azgo.mk:
# GOAMD64 of the level, the CFLAGS of the ports for its cgo, RELRO and BIND_NOW of its link;
# aZ, 12.12.2026 09:34)
AZSUPPORT_USES=	azgo
# the rc.d script rclone, which the official port has not (aZ, 08.12.2026 15:08:
# «надо написать стартуп rc.d скрипт для rclone если нету ещё»): rclone serve
# (s3, webdav, http, sftp...) under daemon(8), as its user, never root, an
# instance per profile, its secrets in a file of root (files/rclone.in);
# files/ here, the official port has no files/ (no patches)
FILESDIR=	${.CURDIR}/files
USE_RC_SUBR=	rclone

.include "${.CURDIR:H:H}/Mk/azsupport-official.mk"
