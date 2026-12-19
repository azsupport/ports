# ftp/py-curl-cffi of azsupport/ports: the official port as it is (Mk/azbsd-official.mk),
# the package py312-curl-cffi of our lang/python312 (aZ, 16.11.2026: ours, in the
# repository azbsd, for the impersonation of yt-dlp, --impersonate): curl_cffi 0.17.0,
# whose extension links the libcurl-impersonate.so of our ftp/curl-impersonate
# (files/patch-libs.json of the official port: the shared library of /usr/local/lib,
# nothing downloaded). yt-dlp 2026.10.26 takes curl_cffi 0.5.10 and 0.10.x through
# 0.17.x (yt_dlp/networking/_curlcffi.py; its release builds pin 0.17.0). Its
# dependencies as the official port has them: py312-cffi and py312-certifi official
# packages, py312-wheel ours.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	ftp/py-curl-cffi

# 0.17.1 before the pin: the version and distinfo of the official port at b5be547a0a (2026-12-18); a pin at or after that
# commit brings them by itself, then these lines go
.MAKEFLAGS:	PORTVERSION=0.17.1
DISTINFO_FILE=	${.CURDIR}/distinfo
# the patches of the official port, in files/ here: patch-pyproject.toml rebased on 0.17.1 (the official
# one, made on 0.17.0, has its version line in the context and applies only with fuzz); patch-libs.json
# as it is; a pin at or after 0.17.1 takes PATCHDIR back with the version lines above
.MAKEFLAGS:	PATCHDIR=${.CURDIR}/files
.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
