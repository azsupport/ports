# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

CATEGORIES=	textproc

MASTERDIR=	${.CURDIR}/../../lang/php85

PKGNAMESUFFIX=	-dom

# files/patch-parentnode_css__selectors.c, as the official textproc/php85-dom has
# it (freebsd-ports c0b9892033cb; the same at b786be424cfd, the base of lang/php85):
# parentnode/css_selectors.c includes "ext/lexbor/lexbor/css/parser.h", a path of
# the source tree of PHP. phpize builds dom outside that tree, against the headers
# lang/php85 installs, and there those of lexbor are ext/lexbor/<core|css|...> (one
# lexbor/ level less), so the patch includes "lexbor/css/parser.h", found through
# the ext/ of php-config --includes, as the other files of dom include lexbor

.include "${MASTERDIR}/Makefile"
