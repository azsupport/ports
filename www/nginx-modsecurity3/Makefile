# www/nginx-modsecurity3: ModSecurity 3 for www/nginx of azsupport/ports, a
# package of its own (aZ, 03.12.2026 16:30: «нужно добавить к nginx-devel модуль
# mod_security, начинай сейчас, это срочно»): the connector ModSecurity-nginx on
# libmodsecurity of security/modsecurity3; the design is in the head of
# www/nginx/Makefile.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

NGINX_AZ_MODULE=	modsecurity3
COMMENT=	ModSecurity 3 module for nginx (of azsupport/ports)
# The archive of the module (the distinfo here, www/nginx/Makefile):
# ModSecurity-nginx at 80e8c64 (07.12.2026), its master, not at b7cf44e (26.09.2026) as
# the official www/nginx-module-modsecurity3: the fixes since, an intervention of the
# rules (a deny) final under "satisfy any" (d61d45e: at b7cf44e, whose handler is in the
# access phase, allow, auth_basic or auth_request let a request the rules denied
# through, the logs saying it was denied) and returned under "satisfy all" (a8387a2), the
# context checked in the handler of the request body (d839e90) and a new transaction
# checked (5b9bac6), create_ctx() returns NULL when it fails (1c69c23), the NUL of the
# Server header not given to the library (165d47e); and since 8de0e0e (25.11.2026, ours
# until 07.12.2026) no transaction for a subrequest, which shares the pool of the main
# request and took its transaction (6efc199: with auth_request the headers of the auth
# subrequest went to phase 3 as those of the response, whose own were never inspected;
# with log_subrequest phase 5 and the audit log ran twice), the output of SSI and
# addition subrequests kept in memory, so that phase 4 inspects an included static file
# sent by sendfile too (3ab4c22), intervention.url freed when the headers are already
# sent (80e8c64: leaked on each such request)
NGINX_AZ_GH_TUPLE=	owasp-modsecurity:ModSecurity-nginx:80e8c64:modsecurity3
MASTERDIR=	${.CURDIR}/../nginx

.include "${MASTERDIR}/Makefile"
