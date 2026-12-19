# www/nginx-vod: the VOD module (nginx-vod-module 1.11.3 of dio-az) of
# www/nginx of azsupport/ports, a package of its own (aZ, 19.11.2026: «давай ветку
# VOD: v1.11.2 тянуть»): HLS, DASH and the other packagers out of MP4 on the fly; the
# design is in the head of www/nginx/Makefile.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

NGINX_AZ_MODULE=	vod
COMMENT=	VOD packager module for nginx (of azsupport/ports)
# The archive of the module (the distinfo here, www/nginx/Makefile):
# nginx-vod-module 1.11.3 of dio-az (30.11.2026), the maintained fork of kaltura that the
# official www/nginx-devel takes for its option VOD: the line v1.x, not main. 1.11.3
# fixes vulnerabilities (vuxml f7fd710e-ed73-11f1-9b74-3497f65b111b of FreeBSD,
# 01.12.2026): the paths of multi URLs that went out of their directory (9871e79), a
# track index of the URI past the track mask (2263625; files/extra-patch-vod-parse-utils
# of ours until then, the patch of the official www/nginx-module-vod of 27.11.2026), the
# size of thumbnails capped (313b6bf) and their codec buffers freed before the answer
# (64fe998), the size of a master playlist with I-frame variants (f685cce)
NGINX_AZ_GH_TUPLE=	dio-az:nginx-vod-module:v1.11.4:vod
MASTERDIR=	${.CURDIR}/../nginx

.include "${MASTERDIR}/Makefile"
