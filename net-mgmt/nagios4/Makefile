# net-mgmt/nagios4 of azsupport/ports in the place of the official one (its Makefile at
# freebsd-ports 46bb8ae70, distinfo, pkg-descr, pkg-plist and files/): Nagios Core 4, the
# monitoring of the servers of aZ (aZ, 16.12.2026 21:09: «делаем свой порт nagios и
# nagios-plugins»), with the options of the official default: NAGPLUGINS (the plugins of
# net-mgmt/nagios-plugins of this tree), COREWINDOW, NANOSLEEP and UNHANDLED_HACK off. The
# paths and the user of the official port: the web files in www/nagios (the CGIs in its
# cgi-bin), the configuration in etc/nagios (the samples *.cfg-sample), the state in
# /var/spool/nagios, the user and the group nagios (181 of the UIDs of the ports), the rc.d
# script nagios.
# 4.5.15 ahead of the pin of tools/build.sh, which has 4.5.14: the official port has it
# (46bb8ae70, 13.12.2026: the version, distinfo and files/patch-html_main.php), a release of
# fixes of the CGIs (its Changelog): a heap buffer overflow in json_escape_string() on an
# invalid multibyte input, an out-of-bounds read in the JSON CGIs, the authorization checks
# the JSON CGIs lacked, the weak entropy of the CSRF cookie. Back to the official port
# (Mk/azbsd-official.mk) when the pin has 46bb8ae70.
# Its libraries: libltdl (the loader of the modules of the event broker) of devel/libltdl,
# libgd, libpng and libjpeg of graphics/gd, graphics/png and graphics/mozjpeg, the ports of
# the libraries of this tree (aZ, 16.12.2026 21:40: the dependencies of Nagios in our ports).
# Without PHP (aZ, 16.12.2026 21:45: «php скрипты от нагиос я не использую и вырезаю»): no
# USES=php (the dependency on a PHP), the PHP pages of the web interface out of the stage and
# of pkg-plist: index.php (the frames of side.php and main.php), side.php (the menu), main.php
# (the start page), includes/utils.inc.php, config.inc.php (the sample of the official port);
# the CGIs (cgi-bin/*.cgi, the entry of the interface: tac.cgi, status.cgi ...), the images,
# the styles, the scripts and the pages of HTML (jsonquery.html, contexthelp/) as they are;
# the message without the lines of PHP of its Apache sample. Ours besides: the line of
# aZsupport.com in the rc.d script, the message and the patches (those of index.php.in and
# main.php apply to the sources still). Its make install strips the programs and the CGIs
# itself (install -s).
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	nagios
DISTVERSION=	4.5.15
PORTREVISION=	${AZBSD_STAMP:U0}
PORTEPOCH=	1
CATEGORIES=	net-mgmt
MASTER_SITES=	https://assets.nagios.com/downloads/nagioscore/releases/
PKGNAMESUFFIX=	4

MAINTAINER=	github@azsupport.com
COMMENT=	Powerful network monitoring system (of azsupport/ports)
WWW=		https://www.nagios.org/

LICENSE=	GPLv2

LIB_DEPENDS=	libltdl.so:devel/libltdl \
		libpng.so:graphics/png \
		libgd.so:graphics/gd

USES=		cpe dos2unix gmake jpeg localbase perl5 ssl
DOS2UNIX_FILES=	contrib/exfoliation/stylesheets/common.css
USE_PERL5=	build
USE_RC_SUBR=	${PORTNAME}

NAGIOSUSER?=	${PORTNAME}
NAGIOSGROUP?=	${PORTNAME}
NAGIOSDIR?=	/var/spool/${PORTNAME}
NAGIOSHTMURL?=	/${PORTNAME}
NAGIOSCGIURL?=	${NAGIOSHTMURL}/cgi-bin

GNU_CONFIGURE=	yes
CONFIGURE_ARGS=	--with-command-user=${NAGIOSUSER} \
		--with-command-group=${WWWGRP} \
		--with-nagios-user=${NAGIOSUSER} \
		--with-nagios-group=${NAGIOSGROUP} \
		--with-htmurl=${NAGIOSHTMURL} \
		--with-cgiurl=${NAGIOSCGIURL} \
		--with-lockfile=${NAGIOSDIR}/${PORTNAME}.lock \
		--with-cgibindir=${WWWDIR}/cgi-bin \
		--with-ssl-inc=${OPENSSLINC} \
		--with-ssl-lib=${OPENSSLLIB} \
		--libexecdir=${PREFIX}/libexec/${PORTNAME} \
		--datadir=${WWWDIR} \
		--sysconfdir=${ETCDIR} \
		--localstatedir=${NAGIOSDIR} \
		--with-httpd-conf=${PREFIX}/etc \
		--with-checkresult-dir=${NAGIOSDIR}/checkresults \
		--disable-statuswrl \
		--enable-event-broker \
		ac_cv_lib_iconv_main=no
CONFIGURE_ENV=	PERL=${PERL}

INSTALL_TARGET=	install install-commandmode install-config

CONFLICTS=	${PORTNAME}

.if defined(NAGIOSWWWDIR)
WWWDIR=	${PREFIX}/${NAGIOSWWWDIR}
.endif
SUB_FILES=	pkg-message
SUB_LIST=	NAGIOSDIR=${NAGIOSDIR} \
		NAGIOSUSER=${NAGIOSUSER} \
		NAGIOSGROUP=${NAGIOSGROUP} \
		NAGIOSHTMURL=${NAGIOSHTMURL} \
		NAGIOSCGIURL=${NAGIOSCGIURL}

.if ${NAGIOSUSER} == ${PORTNAME}
USERS=		${NAGIOSUSER}
.endif
.if ${NAGIOSGROUP} == ${PORTNAME}
GROUPS=		${NAGIOSGROUP}
.endif

PLIST_SUB=	NAGIOSDIR=${NAGIOSDIR} \
		NAGIOSUSER=${NAGIOSUSER} \
		NAGIOSGROUP=${NAGIOSGROUP} \
		WWWGRP=${WWWGRP}

OPTIONS_DEFINE=		NANOSLEEP UNHANDLED_HACK COREWINDOW
OPTIONS_DEFAULT=	NAGPLUGINS
OPTIONS_RADIO=		PLUGINS
OPTIONS_RADIO_PLUGINS=	MONPLUGINS NAGPLUGINS

COREWINDOW_DESC=	Enable the corewindow parameter
NANOSLEEP_DESC=		Use nanosleep in event timing
UNHANDLED_HACK_DESC=	Display passive checks in unhandled queries

COREWINDOW_CONFIGURE_ENABLE=	corewindow
MONPLUGINS_RUN_DEPENDS=		${LOCALBASE}/libexec/${PORTNAME}/check_nagios:net-mgmt/monitoring-plugins
NAGPLUGINS_RUN_DEPENDS=		${LOCALBASE}/libexec/${PORTNAME}/check_nagios:net-mgmt/nagios-plugins
NANOSLEEP_CONFIGURE_ENABLE=	nanosleep

post-patch:
	${REINPLACE_CMD} -e 's/\<77\([0-7]\)\>/75\1/g; s/\<66\([0-7]\)\>/64\1/; /chmod/d; \
		/\.cfg$$/s/$$/-sample/' \
		${WRKSRC}/Makefile.in ${WRKSRC}/base/Makefile.in ${WRKSRC}/cgi/Makefile.in \
		${WRKSRC}/contrib/Makefile.in ${WRKSRC}/html/Makefile.in

post-patch-UNHANDLED_HACK-on:
	${REINPLACE_CMD} -e 's#;serviceprops=42\&#;serviceprops=10\&#g' -e \
		's#;hostprops=42\"#;hostprops=10\"#g' ${WRKSRC}/html/side.php

post-install:
	@${RMDIR} ${STAGEDIR}${PREFIX}/libexec/${PORTNAME}
	@${FIND} ${STAGEDIR}${WWWDIR} -name '*.php' -type f -print -delete | ${SED} -e 's|^|===>  without PHP: |'
	@${RMDIR} ${STAGEDIR}${WWWDIR}/includes

.include <bsd.port.mk>
