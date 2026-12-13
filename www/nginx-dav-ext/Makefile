# www/nginx-dav-ext: nginx-dav-ext-module for www/nginx of azsupport/ports,
# a package of its own (aZ, 18.11.2026: WebDAV as on his server with dav-ext):
# PROPFIND, OPTIONS, LOCK and UNLOCK, with the DAV module of nginx
# (www/nginx-dav). The design is in www/nginx/Makefile; the source of the module (its
# archive in distinfo here) and its patches (files/) are here.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

NGINX_AZ_MODULE=	dav-ext
COMMENT=	WebDAV PROPFIND, OPTIONS, LOCK and UNLOCK for nginx (of azsupport/ports)
# The archive of the module (the distinfo here, www/nginx/Makefile):
# nginx-dav-ext-module 3.0.1 of sysadmin-labs (01.11.2026), the maintained fork of arut
# 3.0.0 (17.12.2018, the last of arut) that the official www/nginx-module-dav-ext takes:
# 3.0.0 with the pull requests #62 (PROPFIND lists the files whose names begin with a
# dot, only . and .. are left out) and #56 (a child it cannot stat no longer fails the
# whole PROPFIND); with files/extra-patch-dav-ext-dav-class (#46, as Alpine: DAV: 1,2
# with LOCK) and extra-patch-dav-ext-propfind-stat (the entry of that child taken back:
# without it the answer had an empty one)
NGINX_AZ_GH_TUPLE=	sysadmin-labs:nginx-dav-ext-module:v3.0.1:dav_ext
NGINX_AZ_PATCHES=	dav_ext:extra-patch-dav-ext-dav-class \
			dav_ext:extra-patch-dav-ext-propfind-stat
MASTERDIR=	${.CURDIR}/../nginx

.include "${MASTERDIR}/Makefile"
