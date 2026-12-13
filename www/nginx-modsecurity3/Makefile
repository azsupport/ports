# www/nginx-modsecurity3: ModSecurity 3 for www/nginx of azsupport/ports, a
# package of its own (aZ, 03.12.2026 16:30: «нужно добавить к nginx-devel модуль
# mod_security, начинай сейчас, это срочно»): the connector ModSecurity-nginx on
# libmodsecurity of security/modsecurity3; the design is in the head of
# www/nginx/Makefile.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

NGINX_AZ_MODULE=	modsecurity3
COMMENT=	ModSecurity 3 module for nginx (of azsupport/ports)
# The archive of the module (the distinfo here, www/nginx/Makefile):
# ModSecurity-nginx at e661e12 (10.12.2026), its master, not at b7cf44e (26.09.2026) as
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
# sent (80e8c64: leaked on each such request); after 80e8c64, the commits of its master:
# a CR or LF in the URL of a redirect of the rules (redirect:/login?next=%{ARGS.next}, decoded
# request data) refused with a 500, else a client injected response headers (c59e2d6), the URL
# copied into the request pool (7c9e714: leaked on each redirect; the next of the header NULL), a
# redirect of phase 3 sent with its Location and none of the replaced response's headers (81381bf),
# the response headers given to the rules as nginx sends them: no deleted or duplicate ones
# (89fb89c, 04a7036), a Content-Length of 0 (cca7e2d), Server, Date and Last-Modified under the
# names nginx sends (111cafa), Transfer-Encoding and Connection (ef5e97b), none of Connection and
# Keep-Alive on HTTP/2 and 3 (d34fb57), HTTP/3 as "HTTP 3.0" (aac926d); modsecurity_transaction_id
# takes exactly one argument (e21361f: more fail nginx -t now, dropped silently before); after
# 496dbba (ours 08.12.2026 to 12.12.2026), the commits of its master up to e661e12: under "satisfy
# any" the access phase ends at the first access handler that admits the client, and in a dynamic
# build, as ours, the handler of an access module loaded with load_module runs before that of the
# connector, whatever the order of the load_module lines: phases 1 and 2 never ran, nothing was
# denied or logged (a bypass of the rules); they run then in the precontent phase, after limit_req
# and limit_conn, before try_files and mirror, subrequests not inspected as before (a3f4b1a,
# 6a7c949); a request phase the library reports as not processed fails the request with a 500,
# where it went on uninspected (dcb2f4b; the releases of libmodsecurity always report it
# processed), with that 500 in the audit log (963861a) and the intervention of a rule that matched
# before the failure enforced (fddc8d1); phase 5 and the audit log run once per transaction, the
# result of msc_process_logging() checked (ec26fd5); the rules see the absolute Location nginx
# sends (8ef8243); an empty client or server address refused with a 500, where NULL went to the
# library, a header the library refuses logged, and nothing appended to the transaction after the
# last buffer of the response body (32989a8); the results of an intervention checked (e9e7126,
# 70b8914), the error log of a refused redirect by modsecurity_use_error_log (67aede5)
NGINX_AZ_GH_TUPLE=	owasp-modsecurity:ModSecurity-nginx:e661e12:modsecurity3
MASTERDIR=	${.CURDIR}/../nginx

.include "${MASTERDIR}/Makefile"
