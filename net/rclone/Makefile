# net/rclone of azsupport/ports: the official port as it is
# (Mk/azbsd-official.mk), rclone (aZ, 15.11.2026), with libfuse of our
# filesystems/fusefs-libs (rclone mount) and the CA store of our
# security/ca_root_nss.
# rclone 1.76.1 (09.12.2026) ahead of the 1.76.0 of the pin (the official port has not taken
# it, 12.12.2026), a security release of the line: local reads and writes out of the root
# through skipped or swapped symlinks (GHSA-m37p-m8f8-xmgf, GHSA-5wv3-crj9-jw4r,
# GHSA-g3mf-7mc3-g25h), serve s3 copying from an empty bucket read files of the served root
# (GHSA-4676-56q3-3xcf), serve webdav locks with --auth-proxy (GHSA-gfgg-6j9x-grfq), the user
# of a client certificate of lib/http (GHSA-hr55-97hj-34hr), config values with newlines
# (GHSA-3q5q-6wjr-539h), cache, gitannex and the rc (DNS rebinding, cross-origin POST,
# unauthenticated reads), and its build on Go 1.27.5 (docs/content/changelog.md of v1.76.1).
# The version a variable of the command line (the DISTVERSION= of the official Makefile does
# not replace it), the distinfo here (its .mod and .zip of proxy.golang.org: distinfo.yml run
# 49008469550); the files of the official port the same. Back to the official port as it is
# once the pin has 1.76.1 or later.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	net/rclone
.MAKEFLAGS:	DISTVERSION=1.76.1
DISTINFO_FILE=	${.CURDIR}/distinfo
# built by the go of lang/go127 of this tree with the flags of the ports (Mk/Uses/azgo.mk:
# GOAMD64 of the level, the CFLAGS of the ports for its cgo, RELRO and BIND_NOW of its link;
# aZ, 12.12.2026 09:34)
AZBSD_USES=	azgo
# the rc.d script rclone, which the official port has not (aZ, 08.12.2026 15:08:
# «надо написать стартуп rc.d скрипт для rclone если нету ещё»): rclone serve
# (s3, webdav, http, sftp...) under daemon(8), as its user, never root, an
# instance per profile, its secrets in a file of root (files/rclone.in);
# files/ here, the official port has no files/ (no patches)
FILESDIR=	${.CURDIR}/files
USE_RC_SUBR=	rclone

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
