# www/nginx-vts: the vhost traffic status module (VTS) of www/nginx of
# azsupport/ports, a package of its own (aZ, 17.11.2026: in the place of the API of
# Angie): the traffic of the server, upstream and cache zones as JSON, Prometheus and its
# HTML page; the design is in the head of www/nginx/Makefile.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

NGINX_AZ_MODULE=	vts
COMMENT=	Virtual host traffic status module for nginx (of azsupport/ports)
# The archive of the module (the distinfo here, www/nginx/Makefile):
# VTS at 128ccd2 (10.11.2026), not at c382342 (24.05.2025) as the official
# www/nginx-devel: its fixes since, among them the overCounts of the cache zones in the
# JSON in the wrong order (cc73da6: every value of them shifted) and the status code
# counters of a node freed and cleared with it (b8ebf46, 1588db1)
NGINX_AZ_GH_TUPLE=	vozlt:nginx-module-vts:128ccd2:vts
MASTERDIR=	${.CURDIR}/../nginx

.include "${MASTERDIR}/Makefile"
