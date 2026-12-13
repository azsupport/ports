# www/nginx-cache-purge: the cache_purge module of www/nginx of
# azsupport/ports, a package of its own (aZ, 17.11.2026): proxy_cache_purge,
# fastcgi_cache_purge, scgi_cache_purge and uwsgi_cache_purge remove an entry of the
# cache; the design is in the head of www/nginx/Makefile.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

NGINX_AZ_MODULE=	cache-purge
COMMENT=	Cache purge module for nginx (of azsupport/ports)
# The archive of the module (the distinfo here, www/nginx/Makefile):
# ngx_cache_purge 4.0.2 of nginx-modules (aZ, 02.12.2026: «переходим»), the version of
# the official www/nginx-module-cache-purge: the configuration of proxy from the
# ngx_http_proxy_module.h nginx exports since 1.29.4, its copies of the fastcgi, scgi and
# uwsgi configuration structures match those of nginx 1.31.11 (as of 1.31.10: nginx did
# not change those three modules in between); a missing entry
# is 200 no_match (412 before), JSON the default response; partial keys (a trailing *),
# purge_all, its background queue, status, generation keys and REFRESH opt-in
NGINX_AZ_GH_TUPLE=	nginx-modules:ngx_cache_purge:4.0.2:cache_purge
MASTERDIR=	${.CURDIR}/../nginx

.include "${MASTERDIR}/Makefile"
