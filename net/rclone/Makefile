# net/rclone of azsupport/ports: the official port as it is
# (Mk/azbsd-official.mk), rclone (aZ, 15.11.2026), with libfuse of our
# filesystems/fusefs-libs (rclone mount) and the CA store of our
# security/ca_root_nss.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net/rclone
# the rc.d script rclone, which the official port has not (aZ, 08.12.2026 15:08:
# «надо написать стартуп rc.d скрипт для rclone если нету ещё»): rclone serve
# (s3, webdav, http, sftp...) under daemon(8), as its user, never root, an
# instance per profile, its secrets in a file of root (files/rclone.in);
# files/ here, the official port has no files/ (no patches)
FILESDIR=	${.CURDIR}/files
USE_RC_SUBR=	rclone

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
