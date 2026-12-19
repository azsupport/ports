# Since 21.11.2026 the FPM and the CGI of PHP 8.4 are ports of their own,
# www/php84-fpm and www/php84-cgi (the packages php84-fpm and php84-cgi; aZ,
# 21.11.2026: «давай еще разделим php-cgi и php-fpm на отдельные порты и
# соответственно phpXX-cgi phpXX-fpm и подредактируй название rc.d под новые названия
# в php-fpm»; «тут тоже php84-»), built by this Makefile with the SAPI alone
# (AZBSD_PHP_SAPI); this core has the CLI. What follows of the FPM is theirs.
#
# PHP 8.4 of azsupport/php-src for the overlay azsupport/ports: the official
# port lang/php84 of freebsd-ports 1a235373d266 (the ports commit of PHP 8.4 in
# php-src freebsd/targets.conf), changed as lang/php74, lang/php81, lang/php82
# and lang/php83 are (see their heads; the same decisions of aZ, 08.11.2026),
# for the framework of the pinned tree (f16b6dd0f7c1). What differs, and why:
#
# - Source: the dated release tarball of the fork azsupport/php-src, PHP 8.4.29
#   (the latest php-8.4 tag of php-src) with the patches of the official port,
#   and a configure generated with them: no files/patch-*, no buildconf (no
#   autoreconf). Of the patches the fork leaves out (php-src
#   freebsd/patches/8.4/SKIPPED), the include of ext/php_config.h in
#   main/php_config.h (patch-configure.ac) is added in post-configure, as in
#   lang/php74; the LibreSSL patch of ext/openssl the official port applies only
#   with a LibreSSL (the OpenSSL here is that of the base system). The checks of
#   the ifunc and target attributes on FreeBSD and the option
#   --with-openssl-legacy-provider (php84-openssl-legacy) are upstream since PHP
#   8.4: the fork needs no patch for them. A new dated release of the same
#   version: AZBSD_PHP_RELEASE and distinfo.
# - No PECL extension (aZ, 07.12.2026): each is a port of its own archive on
#   GitHub, a slave of this port with its Makefile.pecl, distinfo and files/
#   (AZBSD_PECL of Makefile.ext), so a new release of one builds again only
#   its ports.
# - PORTREVISION is the stamp of the build, AZBSD_STAMP of the builder (0 without
#   it; Mk/bsd.overlay.mk); the modules take it from here.
# - Versions side by side: every path of PHP 8.4 has 84 in it: bin/php84 ...
#   (--program-suffix=84), etc/php84 (php.ini by @sample from php.ini.sample:
#   php.ini-production with the defaults of azbsd, files/php.ini-az-84.in, at its
#   end; errors in /var/log/php84_error.log, made at install when missing; FPM
#   with /var/run/php84-fpm.pid, /var/log/php84-fpm.log, the pool www on
#   /var/run/php84-fpm.sock), the scan dir etc/php84/conf.d, lib/php84 (the
#   build files of phpize84), include/php84, share/php84, etc/rc.d/php84_fpm,
#   libexec/apache24/libphp84.so (www/mod_php84); the modules in
#   lib/php/20240924 as the ports. No CONFLICTS_INSTALL with other versions.
# - Libraries: libxml2 and argon2 of azbsd, the ports of their official origins
#   textproc/libxml2 and security/libargon2 with the official names of their packages
#   (LIB_DEPENDS; aZ, 14.12.2026: until then azbsd/libxml2 and azbsd/argon2 in
#   /usr/local/azbsd, by a file, with that run path), in /usr/local/lib with the hints of
#   ldconfig, no run path, found by their pkg-config; PCRE2 the shared library of devel/pcre2
#   of this tree, not the one the fork bundles (no option PCRE). OpenSSL is
#   not in the core (the official one has
#   --with-openssl): it is the module php84-openssl or php84-openssl-legacy, as
#   in lang/php74, so no USES=ssl here and php.conf has no openssl in
#   PHP_EXT_INC. So not the --with-openssl-argon2 of the official 8.4 either
#   (the argon2 of OpenSSL 3.2 and later of its core, where OpenSSL is the base
#   one of FreeBSD 15): password_hash() with argon2 in the core is that of
#   ext/standard with the libargon2 of azbsd, as for 7.4 to 8.3 (the module
#   openssl of 8.4 registers its own argon2 only where the core has none). No
#   USES=localbase: no library of the ports.
# - Options: no MYSQLND (the module php84-mysqlnd), no PCRE (above); EMBED and
#   DTRACE off by default; PHPDBG off is --disable-phpdbg (8.4 builds phpdbg by
#   default too). OPcache is the module php84-opcache; this PHP loads modules.
# - The compiler: GCC of the ports for the C, at build time only (USES=azgcc,
#   Mk/Uses/azgcc.mk), as lang/php74: the core, mod_php84 and the modules but
#   intl, swoole, openswoole, imagick and gmagick (the base clang).
# - pkg-message: ours (php.ini, the profiles, php84-fpm), not the notice of the
#   official port on session.upload_progress: its patch of php.ini-production and
#   php.ini-development, a mitigation until the fixed release, is not taken (8.4.28
#   has the fix: freebsd/patches/8.4/SKIPPED of azsupport/php-src).
# - post-install: zend_property_hooks.h and zend_lazy_objects.h installed as
#   the official port does (make install of 8.4.27 installs them already).
# - Profiles: bin/php84-profile (files/php-profile.in, the template of every
#   version) and the profiles of the rc.d script php84_fpm, as lang/php74.
# - The Apache module (PKGNAMEPREFIX mod_): libphp84.so (8.x builds
#   libs/libphp.so: aZ, libphpXY.so for every version), not loaded by itself.
# - opcache.huge_code_pages = 1 of our php.ini works on FreeBSD (aZ, 15.12.2026: «сделай
#   чтобы худжепейджес заработали на фрибсд и чтобы не было ошибок»): since the release
#   261215 the fork has compat-opcache-huge-code-pages.patch (php-src
#   freebsd/patches/8.4). The code of bin/php84, bin/php84-cgi and sbin/php84-fpm goes
#   onto 2 MB pages of physical memory: a largepage shm object mapped over it in one
#   step, read and execute only, never writable, also with kern.elf64.allow_wx=0;
#   php84-fpm lets the kernel make such pages free, the CLI and the CGI take them when
#   they are free; with none PHP runs as without the option and says nothing. Before,
#   the option did nothing here. The code of the move is in opcache.so
#   (www/php84-opcache); the configure of the fork links the programs with
#   -z max-page-size=2097152, so that they load at a 2 MB boundary.
#
# The slave ports, the modules php84-<module>: a slave's Makefile sets
#	CATEGORIES=	<category>
#	PKGNAMESUFFIX=	-<module>
#	MASTERDIR=	${.CURDIR}/../../lang/php84
#	.include "${MASTERDIR}/Makefile"
# With PKGNAMESUFFIX defined this Makefile includes ${MASTERDIR}/Makefile.ext
# (the rules of the modules, as for lang/php74 to lang/php83; the official
# file has them inline) and ends with bsd.port.post.mk. Makefile.ext gets from
# here PORTNAME, DISTVERSION?= (the Makefile.pecl of a PECL extension sets its own),
# PORTREVISION, CATEGORIES?=, MASTER_SITES, DISTNAME (without DISTVERSION),
# DIST_SUBDIR, distinfo (through MASTERDIR), MAINTAINER, WWW, LICENSE, USES
# (azgcc compiler:c11 cpe gnome pkgconfig tar:xz) and PHP_VER (84).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	php84
DISTVERSION?=	8.4.29
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES?=	lang devel www
MASTER_SITES=	https://github.com/azsupport/php-src/releases/download/freebsd-8.4-${AZBSD_PHP_RELEASE}/
DISTNAME=	php-8.4.29-fbsd-${AZBSD_PHP_RELEASE}
DIST_SUBDIR=	php

MAINTAINER=	github@azsupport.com
COMMENT=	PHP Scripting Language (8.4.X branch of azsupport/php-src)
WWW=		https://github.com/azsupport/php-src

LICENSE=	PHP301

USES+=		compiler:c11 cpe gnome pkgconfig tar:xz
# GCC of the ports for the C, at build time only (Mk/Uses/azgcc.mk)
USES+=		azgcc
CPE_PRODUCT=	php
PHP_VER=	84

# the dated release of the fork: its tag freebsd-8.4-<date>-<commit>; DISTNAME
# without DISTVERSION, which the Makefile.pecl of a PECL extension sets to its version
AZBSD_PHP_RELEASE=	261219-7d70f887

# the files of this port that the ports needing it need not see (tools/build.sh),
# as in lang/php74: run-time files of the core only (post-install, USE_RC_SUBR,
# SUB_FILES), read by no module and not by mod_php84: the block of azbsd for
# php.ini, bin/php84-profile and pkg-message
AZBSD_HASH_NOT_FOR_DEPENDENTS=	${MASTERDIR}/files/php.ini-az-84.in ${MASTERDIR}/files/php-profile.in \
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
# the row "Build Provider" of phpinfo() (PHP_BUILD_PROVIDER of configure.ac):
# AZBSD_VENDOR of Mk/bsd.overlay.mk
CONFIGURE_ENV+=	PHP_BUILD_PROVIDER="${AZBSD_VENDOR}"
LDFLAGS+=	-L${LOCALBASE}/lib
# PCRE2: the shared library of devel/pcre2 of this tree, not the one the fork
# bundles (aZ, 10.11.2026: our ports link each other's shared libraries; one PCRE2
# for PHP, Apache, git, nginx): --with-external-pcre, its flags by hand (since
# 10.11.2026, when the pkg-config of the core was that of the shared tree of azbsd):
# pcre2.h and libpcre2-8.so alone in a directory of the work (links to those of
# /usr/local; pre-configure), -lpcre2-8 by its -L; no
# run path, libpcre2-8.so.0 is in /usr/local/lib, one of ldconfig. The modules
# find pcre2.h, which php_pcre.h of 8.4 includes as <pcre2.h> (7.4 to 8.3: "pcre2.h",
# next to it), in the first include directory of php-config --includes: the link
# include/php84/php/pcre2.h (post-install; php84-swoole, build.yml 42905358029)
LIB_DEPENDS+=	libpcre2-8.so:devel/pcre2
CONFIGURE_ARGS+=	--with-external-pcre
CONFIGURE_ENV+=	PCRE2_CFLAGS="-I${WRKDIR}/pcre2" \
		PCRE2_LIBS="-lpcre2-8"
LDFLAGS+=	-L${WRKDIR}/pcre2

# the directory of the modules: ZEND_MODULE_API_NO of PHP 8.4, as the ports
PHP_EXT_DIR=	20240924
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

# The Apache module of the version, libphp84.so (aZ: libphpXY.so for every
# version; the official name is libphp.so), not loaded by itself: the package
# brings etc/apache24/modules.d/280_mod_php84.conf.sample to copy (one PHP
# module per Apache instance). It uses etc/php84 and the modules of php84.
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

# the FPM and the CGI of the version, www/php84-fpm and www/php84-cgi (AZBSD_PHP_SAPI):
# the SAPI alone, with etc/php84 and the modules of php84
.  if defined(AZBSD_PHP_SAPI)
RUN_DEPENDS+=	${LOCALBASE}/include/php84/php/main/php.h:lang/php84
.    if ${AZBSD_PHP_SAPI} == fpm
COMMENT=	FastCGI Process Manager of PHP (8.4.X branch of azsupport/php-src)
SUB_FILES+=	pkg-message
SUB_LIST+=	PHP_VER=${PHP_VER}
.    else
COMMENT=	CGI of PHP (8.4.X branch of azsupport/php-src)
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
	@${ECHO_CMD} "PHP_EXT_INC=hash json pcre random spl" >> ${WRKDIR}/php.conf

test: build
	@(cd ${WRKSRC} && ${MAKE} test)

# bin/php84-profile, the pkg-message (profiles, php.ini) and the block of azbsd
# for php.ini, from templates (PHP_VER; the block one file per version); in
# files/, so that the modules do not take the message
SUB_FILES+=	php-profile pkg-message php.ini-az-${PHP_VER}
SUB_LIST+=	PHP_VER=${PHP_VER}

# etc/php84: php.conf (the version for Mk/Uses/php.mk), php.ini-development,
# php.ini-production and php.ini.sample (php.ini-production with the block of
# azbsd at its end; php.ini by @sample); the empty directories of the modules: the
# scan dir etc/php84/conf.d and lib/php/20240924 (@dir)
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

post-install-CLI-on:
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/bin/php${PHP_VER}

post-install-EMBED-on:
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/lib/php${PHP_VER}/libphp.so

post-install-PHPDBG-on:
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/bin/phpdbg${PHP_VER}

.  elif defined(AZBSD_PHP_SAPI)
# the SAPI alone: sbin/php84-fpm with its configuration and status page, or
# bin/php84-cgi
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
