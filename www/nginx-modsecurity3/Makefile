# www/nginx-modsecurity3: ModSecurity 3 for www/nginx of azsupport/ports, a
# package of its own (aZ, 03.12.2026 16:30: «нужно добавить к nginx-devel модуль
# mod_security, начинай сейчас, это срочно»): the connector ModSecurity-nginx on
# libmodsecurity of security/modsecurity3; the design is in the head of
# www/nginx/Makefile.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

NGINX_AZ_MODULE=	modsecurity3
COMMENT=	ModSecurity 3 module for nginx (of azsupport/ports)
# The archive of the module (the distinfo here, www/nginx/Makefile):
# ModSecurity-nginx 1.0.5 (the tag v1.0.5, 8fc992d, 14.12.2026), on libmodsecurity 3.0.18 of
# security/modsecurity3 (aZ, 14.12.2026 21:28: «обновляй», their changes of behaviour taken),
# not at b7cf44e (26.09.2026) as the official www/nginx-module-modsecurity3; from 03.12.2026 to
# 14.12.2026 its master (8de0e0e, 496dbba, e661e12). Its directives: those of the section
# modsecurity3 of www/nginx/Makefile and modsecurity_early_hints, new in 1.0.5. The fixes of
# 1.0.5 after e661e12, eleven advisories: GHSA-7748-q8qp-wp28 a connection and a request kept
# for ever when nginx rejects the request body, GHSA-h468-rphv-32xj an error_page parked after a
# failed read of the body (both a DoS), GHSA-x7j5-xv47-cxxw a body in a temporary file that could
# not be opened again passed uninspected (read now through the descriptor of nginx),
# GHSA-r356-2ww2-r69w a crash on a NULL r->request_body with error_page 413, GHSA-278m-3w2f-cc2q a
# request nginx rejected before the access phase and served by an error_page to a backend never
# inspected, GHSA-3456-jqw9-4gr4 an internal redirect (try_files, index, X-Accel-Redirect) past
# the rules of the location it leads to, GHSA-7hhv-x783-78j8 a deny of phase 3 not enforced when
# the error page is not sent at once, and a crash on fastcgi_pass, GHSA-jqxg-36p5-9cm3 phase 4
# skipped when the upstream closes early or the client goes, GHSA-qhmw-95pf-vvf2 an abort on
# HTTP/2 without :method, GHSA-92w2-mw7w-rqh4 a Range chose which bytes phase 4 saw,
# GHSA-mqhv-6cqv-jxp6 the bytes of a compressed response inspected as they are
# (GHSA-4p43-6vgc-x9j9 is 3ab4c22, ours since 07.12.2026: a test of it only); the 103 Early
# Hints of a proxied server not forwarded uninspected (97b265c, #439: modsecurity_early_hints
# drop, the default, or pass, and a warning at the load of a configuration with early_hints and
# modsecurity on and neither); the error string of a rule set that fails to load freed (#398).
# Its changes of behaviour (its CHANGES and README), in pkg-message: where modsecurity is on,
# nginx answers no Range (the client's Range and If-Range taken away once the rules saw them, no
# Accept-Ranges; proxy_pass and the other upstream modules still pass them on), gives the rules
# no body whose Content-Encoding names a compression (gzip_static, brotli_static and zstd_static
# files, a backend that compresses; what gzip, brotli and zstd of nginx compress, they compress
# after the rules: the module, loaded with load_module, comes before postpone in the list of
# modules, after them, and its filters run first), sends no 103 Early Hints, inspects a request
# again with the rules of the location an internal redirect leads to (a new transaction: the
# rules both locations inherit run twice, two audit records), inspects a request nginx rejected
# before the access phase on its error_page (an HTTP/1 request line it refused: logged, not
# enforced), enforces the phase 2 verdict on the part of a body read before a failure there, and
# reads the output of SSI and slice into memory, not by sendfile. The archive of GitHub: the same
# from codeload and from archive/refs/tags, its 107 files those of the tag (distinfo.yml
# 49386444975). Before it, at e661e12 (10.12.2026), the fixes since b7cf44e: an intervention of the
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
# 70b8914), the error log of a refused redirect by modsecurity_use_error_log (67aede5).
# After v1.0.5, files/extra-patch-modsecurity3-satisfy-any-redirect: 588704d of its master
# (15.12.2026), under "satisfy any" the rules of the location an internal redirect leads to
# (try_files, index, error_page, X-Accel-Redirect, a named location) ran no more once an access
# module had admitted the request before the connector: the precontent handler kept the
# transaction of the first location, and a request those rules deny went through the redirect
NGINX_AZ_GH_TUPLE=	owasp-modsecurity:ModSecurity-nginx:v1.0.5:modsecurity3
NGINX_AZ_PATCHES=	modsecurity3:extra-patch-modsecurity3-satisfy-any-redirect
MASTERDIR=	${.CURDIR}/../nginx

.include "${MASTERDIR}/Makefile"
