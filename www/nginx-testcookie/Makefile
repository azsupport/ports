# www/nginx-testcookie: the testcookie module of www/nginx of azsupport/ports,
# a package of its own (aZ, 17.11.2026): a client is served only after it gives back the
# cookie the module sets (with a redirect or a page), so bots that keep no cookies are not;
# the design is in the head of www/nginx/Makefile.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

NGINX_AZ_MODULE=	testcookie
COMMENT=	Cookie challenge module for nginx (of azsupport/ports)
# The archive of the module (the distinfo here, www/nginx/Makefile):
# testcookie at de7ca88 (14.11.2026), with the fixes of that day: two heap buffer
# overflows (#87), a read past the query (#90), the request body discarded before the
# refresh page (#89), $testcookie_set of a whitelisted client (#95); the FreeBSD tree has
# it only for Angie (www/angie-module-testcookie), at 7d263d43, before them
NGINX_AZ_GH_TUPLE=	kyprizel:testcookie-nginx-module:de7ca88:testcookie
MASTERDIR=	${.CURDIR}/../nginx

.include "${MASTERDIR}/Makefile"
