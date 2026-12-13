# www/fcgiwrap of azsupport/ports in the place of the official one (its Makefile,
# pkg-descr, rc.d script and patch of the manual page at freebsd-ports 7db71032fc):
# fcgiwrap, the FastCGI server that runs CGI scripts for nginx, on the libfcgi of
# fcgi-devkit (www/fcgi of the FreeBSD repository; aZ, 20.11.2026), 1.1.1 (30.11.2026)
# ahead of the official 1.1.0 (aZ, 02.12.2026: «бери»): the input of a request is read
# to its end before the next request is accepted (0871710: a script that left its body
# unread left it on a kept connection, fastcgi_keep_conn on, where libfcgi could take it
# for a request of its own), FCGI_CHDIR (the working directory of a script, - for none),
# and what the official port had as a patch or we had: -p (only the scripts given are
# run), the unix socket removed at SIGTERM and SIGINT, the parent of the preforked children
# no more busy in its SIGCHLD handler (2041deb). Our patches (each file of files/ says
# what and where from): the CGI child of a failed request stopped (kill() with its
# arguments swapped; upstream pull request #44, as Gentoo carries it), the address of the
# socket zeroed before bind() (of the official patch of fcgiwrap.c), -p in the manual page.
# Back to the official port (Mk/azbsd-official.mk) when the pin has 1.1.1.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	fcgiwrap
PORTVERSION=	1.1.1
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	www

MAINTAINER=	github@azsupport.com
COMMENT=	Simple FastCGI wrapper for CGI scripts (of azsupport/ports)
WWW=		https://github.com/gnosek/fcgiwrap

LICENSE=	MIT
LICENSE_FILE=	${WRKSRC}/COPYING

LIB_DEPENDS=	libfcgi.so:www/fcgi

USES=		autoreconf gmake pkgconfig

USE_GITHUB=	yes
GH_ACCOUNT=	gnosek

USE_RC_SUBR=	fcgiwrap

GNU_CONFIGURE=			yes
GNU_CONFIGURE_MANPREFIX=	${PREFIX}/share

CPPFLAGS+=	-I${LOCALBASE}/include
LDFLAGS+=	-L${LOCALBASE}/lib

PLIST_FILES=	share/man/man8/fcgiwrap.8.gz \
		sbin/fcgiwrap

post-patch:
	@${REINPLACE_CMD} -e 's/@prefix@@mandir@/@mandir@/'\
		${WRKSRC}/Makefile.in

post-install:
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/sbin/fcgiwrap

.include <bsd.port.mk>
