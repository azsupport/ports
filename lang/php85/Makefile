# PHP 8.5 of azsupport/php-src for the overlay azsupport/ports (aZ, 04.12.2026:
# «добавляй порт 8.5»; 8.5 fully, every module of 8.4): lang/php84 of this tree
# (its head says what differs from the official port, and why) for PHP 8.5, with the
# official port lang/php85 of freebsd-ports b786be424cfd (the ports commit of PHP
# 8.5 in php-src freebsd/targets.conf). What 8.5 changes:
#
# - Source: the dated release tarball of the fork azsupport/php-src, PHP 8.5.14
#   (the latest php-8.5 tag of php-src) with the patches of the official port,
#   and a configure generated with them, as for 8.4 (no files/patch-*, no
#   buildconf). Of the patches the fork leaves out (php-src
#   freebsd/patches/8.5/SKIPPED), the include of ext/php_config.h in
#   main/php_config.h (patch-configure.ac) is added in post-configure, as for
#   8.4. No USES=bison of the official 8.5: the parsers are in the tarball
#   (makedist), and configure asks for bison only when they are missing. A new
#   dated release of the same version: AZBSD_PHP_RELEASE and distinfo.
# - No PECL extension (aZ, 07.12.2026): each is a port of its own archive on
#   GitHub, a slave of this port with its Makefile.pecl, distinfo and files/
#   (AZBSD_PECL of Makefile.ext), so a new release of one builds again only
#   its ports.
# - OPcache is built into PHP 8.5 (upstream: always, no opcache.so), so there is
#   no module php85-opcache: the core has it, php.conf lists it in PHP_EXT_INC,
#   and its JIT is the default of configure (no option JIT, no capstone, as the
#   module of 8.4). The fix of OPcache for the ionCube Loader that
#   www/php84-opcache carries as files/patch-ZendAccelerator.c is in the tarball
#   (php-src freebsd/patches/8.5/compat-opcache-ioncube-stream.patch), so that the
#   core, mod_php85 and php85-fpm have it.
# - lexbor and uri are built into PHP 8.5 (no option): post-install copies the
#   headers of ext/lexbor, as the official port, for the modules that include
#   them (dom); make install puts those of ext/uri.
# - uriparser, the library of ext/uri (Uri\Rfc3986), is the shared one of
#   net/uriparser of this tree (--with-external-uriparser), not the copy of
#   ext/uri/uriparser that PHP compiles in (aZ, 19.12.2026 06:30: «а у нас все
#   вшитые библиотеки в пхп что мы используем залинкованы на внешние в целях
#   новизны и защиты от уязвимостей?»): a new release of uriparser comes without a
#   new PHP. 8.5.14 has the same uriparser 1.0.3; the headers of ext/uri that
#   make install puts include none of uriparser, so the modules do not need it.
# - Versions side by side as for 8.4: bin/php85, bin/php85-profile, etc/php85
#   (files/php.ini-az-85.in), /var/log/php85_error.log, lib/php85, include/php85,
#   share/php85, libexec/apache24/libphp85.so (www/mod_php85); the modules in
#   lib/php/20250925 (ZEND_MODULE_API_NO of 8.5).
# - Libraries, options, the compiler (USES=azgcc), the profiles, the FPM and the
#   CGI (www/php85-fpm, www/php85-cgi) and the modules (Makefile.ext): as for 8.4.
# - opcache.huge_code_pages = 1 of our php.ini works on FreeBSD (aZ, 15.12.2026: «сделай
#   чтобы худжепейджес заработали на фрибсд и чтобы не было ошибок»): since the release
#   261215 the fork has compat-opcache-huge-code-pages.patch (php-src
#   freebsd/patches/8.5). The code of bin/php85, bin/php85-cgi and sbin/php85-fpm goes
#   onto 2 MB pages of physical memory: a largepage shm object mapped over it in one
#   step, read and execute only, never writable, also with kern.elf64.allow_wx=0;
#   php85-fpm lets the kernel make such pages free, the CLI and the CGI take them when
#   they are free; with none PHP runs as without the option and says nothing. Before,
#   8.5 warned twice at every start ("executable base address not found", "program
#   section not found") and moved nothing. The programs load at a 2 MB boundary by the
#   section .remap_stub of OPcache, as upstream has it.
#
# The slave ports, the modules php85-<module>: a slave's Makefile sets
#	CATEGORIES=	<category>
#	PKGNAMESUFFIX=	-<module>
#	MASTERDIR=	${.CURDIR}/../../lang/php85
#	.include "${MASTERDIR}/Makefile"
# With PKGNAMESUFFIX defined this Makefile includes ${MASTERDIR}/Makefile.ext
# (the rules of the modules) and ends with bsd.port.post.mk. Makefile.ext gets
# from here PORTNAME, DISTVERSION?= (the Makefile.pecl of a PECL extension sets its own),
# PORTREVISION, CATEGORIES?=, MASTER_SITES, DISTNAME (without DISTVERSION),
# DIST_SUBDIR, distinfo (through MASTERDIR), MAINTAINER, WWW, LICENSE, USES
# (azgcc compiler:c11 cpe gnome pkgconfig tar:xz) and PHP_VER (85).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	php85
DISTVERSION?=	8.5.14
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES?=	lang devel www
MASTER_SITES=	https://github.com/azsupport/php-src/releases/download/freebsd-8.5-${AZBSD_PHP_RELEASE}/
DISTNAME=	php-8.5.14-fbsd-${AZBSD_PHP_RELEASE}
DIST_SUBDIR=	php

MAINTAINER=	github@azsupport.com
COMMENT=	PHP Scripting Language (8.5.X branch of azsupport/php-src)
WWW=		https://github.com/azsupport/php-src

LICENSE=	PHP301

USES+=		compiler:c11 cpe gnome pkgconfig tar:xz
# GCC of the ports for the C, at build time only (Mk/Uses/azgcc.mk)
USES+=		azgcc
CPE_PRODUCT=	php
PHP_VER=	85

# the dated release of the fork: its tag freebsd-8.5-<date>-<commit>; DISTNAME
# without DISTVERSION, which the Makefile.pecl of a PECL extension sets to its version
AZBSD_PHP_RELEASE=	261219-190cfe45

# the files of this port that the ports needing it need not see (tools/build.sh),
# as in lang/php74: run-time files of the core only (post-install, USE_RC_SUBR,
# SUB_FILES), read by no module and not by mod_php85: the block of azbsd for
# php.ini, bin/php85-profile and pkg-message
AZBSD_HASH_NOT_FOR_DEPENDENTS=	${MASTERDIR}/files/php.ini-az-85.in ${MASTERDIR}/files/php-profile.in \
				${MASTERDIR}/files/pkg-message.in

.if !defined(PKGNAMESUFFIX)
LIB_DEPENDS=	libargon2.so:security/libargon2 \
		libxml2.so:textproc/libxml2

GNU_CONFIGURE=	yes
CONFIGURE_ARGS+=	\
		--disable-all \
		--program-prefix="" \
		--program-suffix=${PHP_VER} \
		--with-config-file-path=${PREFIX}/etc/php${PHP_VER} \
		--with-config-file-scan-dir=${PREFIX}/etc/php${PHP_VER}/conf.d \
		--with-layout=GNU \
		--with-libxml \
		--with-password-argon2=${LOCALBASE} \
		--sysconfdir=${PREFIX}/etc/php${PHP_VER} \
		--libdir=${PREFIX}/lib/php${PHP_VER} \
		--includedir=${PREFIX}/include/php${PHP_VER} \
		--datadir=${PREFIX}/share/php${PHP_VER}
CONFIGURE_ENV=	CPPFLAGS="-I${LOCALBASE}/include" \
		EXTENSION_DIR=${PREFIX}/lib/php/${PHP_EXT_DIR}
# the row "Build Provider" of phpinfo() and the line "Built by" of php -v
# (PHP_BUILD_PROVIDER of configure.ac; 8.5 prints it through php_build_provider()):
# AZBSD_VENDOR of Mk/bsd.overlay.mk (empty before it: no row, no line)
CONFIGURE_ENV+=	PHP_BUILD_PROVIDER="${AZBSD_VENDOR}"
LDFLAGS+=	-L${LOCALBASE}/lib
# PCRE2: the shared library of devel/pcre2 of this tree, not the one the fork
# bundles (aZ, 10.11.2026: our ports link each other's shared libraries; one PCRE2
# for PHP, Apache, git, nginx): --with-external-pcre, its flags by hand (since
# 10.11.2026, when the pkg-config of the core was that of the shared tree of azbsd):
# pcre2.h and libpcre2-8.so alone in a directory of the work (links to those of
# /usr/local; pre-configure), -lpcre2-8 by its -L; no
# run path, libpcre2-8.so.0 is in /usr/local/lib, one of ldconfig. The modules
# find pcre2.h, which php_pcre.h of 8.4 and 8.5 includes as <pcre2.h> (7.4 to 8.3: "pcre2.h",
# next to it), in the first include directory of php-config --includes: the link
# include/php85/php/pcre2.h (post-install; php85-swoole, build.yml 42905358029)
LIB_DEPENDS+=	libpcre2-8.so:devel/pcre2
CONFIGURE_ARGS+=	--with-external-pcre
CONFIGURE_ENV+=	PCRE2_CFLAGS="-I${WRKDIR}/pcre2" \
		PCRE2_LIBS="-lpcre2-8"
LDFLAGS+=	-L${WRKDIR}/pcre2
# uriparser: the shared library of net/uriparser (the head), liburiparser.so.1 in
# /usr/local/lib; configure takes it by pkg-config, liburiparser >= 1.0.0 of
# ext/uri/config.m4
LIB_DEPENDS+=	liburiparser.so:net/uriparser
CONFIGURE_ARGS+=	--with-external-uriparser

# the directory of the modules: ZEND_MODULE_API_NO of PHP 8.5, as the ports
PHP_EXT_DIR=	20250925
PLIST_SUB+=	PHP_EXT_DIR=${PHP_EXT_DIR}

# PR230207 Allow relocations against read-only segments (override lld default)
LDFLAGS_i386=	-Wl,-z,notext

OPTIONS_DEFINE+=CGI CLI DEBUG DTRACE EMBED FPM IPV6 LINKTHR \
				NOASLR PHPDBG ZTS
OPTIONS_DEFAULT=	CLI LINKTHR
OPTIONS_EXCLUDE_DragonFly=	DTRACE
# ld(1) fails to link probes: Relocations in generic ELF (EM: 0)
OPTIONS_EXCLUDE_aarch64=	DTRACE
# dt_modtext:opensolaris/ib/libdtrace/common/dt_link.c: arm not impemented
OPTIONS_EXCLUDE_armv6=	DTRACE
OPTIONS_EXCLUDE_armv7=	DTRACE
OPTIONS_EXCLUDE_riscv64=	DTRACE
NO_OPTIONS_SORT=	yes
OPTIONS_SUB=			yes

CGI_DESC=	Build CGI version
CLI_DESC=	Build CLI version
EMBED_DESC=	Build embedded library
FPM_DESC=	Build FPM version
LINKTHR_DESC=	Link thread lib (for threaded extensions)
PHPDBG_DESC=	Interactive PHP debugger
ZTS_DESC=	Force Zend Thread Safety (ZTS) build

CGI_CONFIGURE_OFF=	--disable-cgi
CGI_VARS=		PHP_SAPI+=cgi
CLI_CONFIGURE_OFF=	--disable-cli
CLI_VARS=		PHP_SAPI+=cli
DEBUG_CONFIGURE_ON=	--enable-debug
DTRACE_CONFIGURE_ON=	--enable-dtrace
EMBED_CONFIGURE_ON=	--enable-embed
EMBED_VARS=		PHP_SAPI+=embed
FPM_CONFIGURE_ON=	--enable-fpm \
			--with-fpm-group=${WWWGRP} \
			--with-fpm-user=${WWWOWN}
FPM_VARS=		PHP_SAPI+=fpm \
			USE_RC_SUBR+=php${PHP_VER}_fpm
IPV6_CONFIGURE_OFF=	--disable-ipv6
LINKTHR_LIBS=		-lpthread
NOASLR_USES=	elfctl
PHPDBG_CONFIGURE_ON=	--enable-phpdbg
PHPDBG_CONFIGURE_OFF=	--disable-phpdbg
PHPDBG_VARS=		PHP_SAPI+=phpdbg
ZTS_CONFIGURE_ON=	--enable-zts
ZTS_CONFIGURE_ENV=	pthreads_working="yes"

DESTDIRNAME=	INSTALL_ROOT

# The Apache module of the version, libphp85.so (aZ: libphpXY.so for every
# version; the official name is libphp.so), not loaded by itself: the package
# brings etc/apache24/modules.d/280_mod_php85.conf.sample to copy (one PHP
# module per Apache instance). It uses etc/php85 and the modules of php85.
.  if defined(PKGNAMEPREFIX)
USES+=			apache
RUN_DEPENDS+=		${LOCALBASE}/include/php${PHP_VER}/php/main/php.h:lang/php${PHP_VER}
PLIST=			${PKGDIR}/pkg-plist.mod
PKGMESSAGE=		${PKGDIR}/pkg-message.mod
MODULENAME=		libphp${PHP_VER}
SHORTMODNAME=		php
WARNING=		"!!! If you have a threaded Apache, you must build ${PHP_PORT} with ZTS support to enable thread-safety in extensions !!!"
WARNING+=	"!!! Consider switching to php-fpm and mod_proxy_fcgi as per Apache httpd recommendations !!!"
.  endif

# the FPM and the CGI of the version, www/php85-fpm and www/php85-cgi (AZBSD_PHP_SAPI):
# the SAPI alone, with etc/php85 and the modules of php85
.  if defined(AZBSD_PHP_SAPI)
RUN_DEPENDS+=	${LOCALBASE}/include/php85/php/main/php.h:lang/php85
.    if ${AZBSD_PHP_SAPI} == fpm
COMMENT=	FastCGI Process Manager of PHP (8.5.X branch of azsupport/php-src)
SUB_FILES+=	pkg-message
SUB_LIST+=	PHP_VER=${PHP_VER}
.    else
COMMENT=	CGI of PHP (8.5.X branch of azsupport/php-src)
.    endif
.  endif

.include <bsd.port.options.mk>

.  if ${PORT_OPTIONS:MNOASLR}
.    if ${PORT_OPTIONS:MCLI}
ELF_FEATURES+=+noaslr:sapi/cli/php
.    endif
.    if ${PORT_OPTIONS:MCGI}
ELF_FEATURES+=+noaslr:sapi/cgi/php-cgi
.    endif
.    if ${PORT_OPTIONS:MPHPDBG}
ELF_FEATURES+=+noaslr:sapi/phpdbg/phpdbg
.    endif
.    if ${PORT_OPTIONS:MFPM}
ELF_FEATURES+=+noaslr:sapi/fpm/php-fpm
.    endif
.  endif

.include <bsd.port.pre.mk>

.  if ${ARCH} == riscv64
CONFIGURE_ARGS+=	--without-pcre-jit
.  endif

.  if ${PORT_OPTIONS:MPHPDBG} && ${PORT_OPTIONS:MDEBUG}
CONFIGURE_ARGS+=	--enable-phpdbg-debug
.  endif

.  if ${PORT_OPTIONS:MCLI} || ${PORT_OPTIONS:MEMBED}
PLIST_SUB+=	SAPI_INC=""
.  else
PLIST_SUB+=	SAPI_INC="@comment "
.  endif

CONFIGURE_ENV+=	ac_cv_decimal_fp_supported="no" \
		lt_cv_path_SED="sed"

post-patch:
	@${TOUCH} ${WRKSRC}/ext/php_config.h

# the FPM of the version: its own pid file and log (php-fpm.conf), the pool www
# on its own socket for the web server (www.conf)
post-patch-FPM-on:
	@${REINPLACE_CMD} -e "s|^;*pid = .*|pid = /var/run/php${PHP_VER}-fpm.pid|" \
		-e "s|^;*error_log = .*|error_log = /var/log/php${PHP_VER}-fpm.log|" \
		-e "s|^;\(pm\.[a-z_]*_servers\)|\1|" \
		${WRKSRC}/sapi/fpm/php-fpm.conf.in
	@${REINPLACE_CMD} -e "s|^listen = .*|listen = /var/run/php${PHP_VER}-fpm.sock|" \
		-e "s|^;*listen\.owner = .*|listen.owner = ${WWWOWN}|" \
		-e "s|^;*listen\.group = .*|listen.group = ${WWWGRP}|" \
		-e "s|^;*listen\.mode = .*|listen.mode = 0660|" \
		${WRKSRC}/sapi/fpm/www.conf.in

# the directory of PCRE2 for configure: pcre2.h and libpcre2-8.so alone
# (PCRE2_CFLAGS and LDFLAGS above)
pre-configure:
	@${MKDIR} ${WRKDIR}/pcre2
	@${LN} -sf ${LOCALBASE}/include/pcre2.h ${LOCALBASE}/lib/libpcre2-8.so ${WRKDIR}/pcre2/

# main/php_config.h includes ext/php_config.h, where the packages of the
# modules add the config.h of their module (Mk/Uses/php.mk): the hunk of
# patch-configure.ac of the official port that the fork does not apply
post-configure:
	@${ECHO_CMD} '#include <ext/php_config.h>' >> ${WRKSRC}/main/php_config.h

.  if !defined(PKGNAMEPREFIX) && !defined(AZBSD_PHP_SAPI)
post-build:
	@${ECHO_CMD} "PHP_VER=${PHP_VER}" > ${WRKDIR}/php.conf
	@${ECHO_CMD} "PHP_VERSION=${PORTVERSION}" >> ${WRKDIR}/php.conf
	@${ECHO_CMD} "PHP_SAPI=${PHP_SAPI}" >> ${WRKDIR}/php.conf
	@${ECHO_CMD} -n "PHP_EXT_DIR=" >> ${WRKDIR}/php.conf
	@${SH} ${WRKSRC}/scripts/php-config --extension-dir | ${SED} -ne 's,^${PREFIX}/lib/php/,,p' >> ${WRKDIR}/php.conf
	@${ECHO_CMD} "PHP_EXT_INC=hash json opcache pcre random spl" >> ${WRKDIR}/php.conf

test: build
	@(cd ${WRKSRC} && ${MAKE} test)

# bin/php85-profile, the pkg-message (profiles, php.ini) and the block of azbsd
# for php.ini, from templates (PHP_VER; the block one file per version); in
# files/, so that the modules do not take the message
SUB_FILES+=	php-profile pkg-message php.ini-az-${PHP_VER}
SUB_LIST+=	PHP_VER=${PHP_VER}

# etc/php85: php.conf (the version for Mk/Uses/php.mk), php.ini-development,
# php.ini-production and php.ini.sample (php.ini-production with the block of
# azbsd at its end; php.ini by @sample); the empty directories of the modules: the
# scan dir etc/php85/conf.d and lib/php/20250925 (@dir); the headers of ext/lexbor
post-install:
	${MKDIR} ${STAGEDIR}${PREFIX}/etc/php${PHP_VER}/conf.d \
		${STAGEDIR}${PREFIX}/lib/php/${PHP_EXT_DIR}
	${LN} -sf ${LOCALBASE}/include/pcre2.h \
		${STAGEDIR}${PREFIX}/include/php${PHP_VER}/php/pcre2.h
	${CAT} ${WRKSRC}/php.ini-production ${WRKDIR}/php.ini-az-${PHP_VER} \
		> ${WRKDIR}/php.ini.sample
	${INSTALL_DATA} ${WRKSRC}/php.ini-development ${WRKSRC}/php.ini-production \
		${WRKDIR}/php.ini.sample ${WRKDIR}/php.conf \
		${STAGEDIR}${PREFIX}/etc/php${PHP_VER}
	${INSTALL_SCRIPT} ${WRKDIR}/php-profile \
		${STAGEDIR}${PREFIX}/bin/php${PHP_VER}-profile
	${INSTALL_DATA} ${WRKSRC}/Zend/zend_property_hooks.h \
		${STAGEDIR}${PREFIX}/include/php${PHP_VER}/php/Zend
	${INSTALL_DATA} ${WRKSRC}/Zend/zend_lazy_objects.h \
		${STAGEDIR}${PREFIX}/include/php${PHP_VER}/php/Zend
	(cd ${WRKSRC}/ext/lexbor && \
		${COPYTREE_SHARE} lexbor ${STAGEDIR}${PREFIX}/include/php${PHP_VER}/php/ext "-name *\.h")

post-install-CLI-on:
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/bin/php${PHP_VER}

post-install-EMBED-on:
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/lib/php${PHP_VER}/libphp.so

post-install-PHPDBG-on:
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/bin/phpdbg${PHP_VER}

.  elif defined(AZBSD_PHP_SAPI)
# the SAPI alone: sbin/php85-fpm with its configuration and status page, or
# bin/php85-cgi
.    if ${AZBSD_PHP_SAPI} == fpm
do-install:
	${MKDIR} ${STAGEDIR}${PREFIX}/sbin ${STAGEDIR}${PREFIX}/etc/php${PHP_VER} \
		${STAGEDIR}${PREFIX}/share/php${PHP_VER}/fpm
	${INSTALL_PROGRAM} ${WRKSRC}/sapi/fpm/php-fpm ${STAGEDIR}${PREFIX}/sbin/php${PHP_VER}-fpm
	${INSTALL_DATA} ${WRKSRC}/sapi/fpm/php-fpm.conf \
		${STAGEDIR}${PREFIX}/etc/php${PHP_VER}/php-fpm.conf.default
	${MKDIR} ${STAGEDIR}${PREFIX}/etc/php${PHP_VER}/php-fpm.d
	${INSTALL_DATA} ${WRKSRC}/sapi/fpm/www.conf \
		${STAGEDIR}${PREFIX}/etc/php${PHP_VER}/php-fpm.d/www.conf.default
	${INSTALL_DATA} ${WRKSRC}/sapi/fpm/status.html \
		${STAGEDIR}${PREFIX}/share/php${PHP_VER}/fpm
.    else
do-install:
	${MKDIR} ${STAGEDIR}${PREFIX}/bin
	${INSTALL_PROGRAM} ${WRKSRC}/sapi/cgi/php-cgi ${STAGEDIR}${PREFIX}/bin/php${PHP_VER}-cgi
.    endif
.  else
do-install:
	${MKDIR} ${STAGEDIR}${PREFIX}/${APACHEMODDIR} \
		${STAGEDIR}${PREFIX}/${APACHEETCDIR}/modules.d
	${INSTALL_LIB} ${WRKSRC}/libs/libphp.so \
		${STAGEDIR}${PREFIX}/${APACHEMODDIR}/${MODULENAME}.so
	${INSTALL_DATA} ${FILESDIR}/280_mod_php${PHP_VER}.conf.sample \
		${STAGEDIR}${PREFIX}/${APACHEETCDIR}/modules.d
.  endif

.else
.include "${MASTERDIR}/Makefile.ext"
.endif
.include <bsd.port.post.mk>
