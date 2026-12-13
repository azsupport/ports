# mail/postfix: the Postfix of azsupport/ports in the place of the official
# mail/postfix (aZ, 15.11.2026) and, by its slave port mail/postfix-mysql, of its
# flavor mysql (the MySQL maps). The official port with aZ's options (those of his
# servers): EAI (SMTPUTF8), PCRE2, TLS and TLSRPT; no Berkeley DB of the ports,
# blocklistd, CDB, LDAP, LMDB (no lmdb: tables on his servers), MongoDB, NIS,
# PostgreSQL, Cyrus SASL (Dovecot SASL is always built in), SQLite, the test
# programs and the docs (the official default has blocklistd, CDB and LMDB too).
# The libraries of our ports, as shared ones (aZ, 10.11.2026: our ports link each
# other's shared libraries): ICU of azbsd for EAI, with the run path /usr/local/azbsd/lib
# (its headers alone in a directory of the work), PCRE2 of devel/pcre2, libtlsrpt
# of mail/libtlsrpt and, in postfix-mysql, the client library of
# databases/mariadb1011-client (mysql=10.11m of tools/make.conf.in; the official one takes icu, pcre2, libtlsrpt and
# the MySQL 8.4 client of the ports); the OpenSSL of security/openssl of this tree. No flavors:
# postfix-mysql is a slave port, as the variants of our other ports.
# The configuration root's (aZ, 08.12.2026 15:41: «почему бы не делать рута
# владельцем, а группой юзера программы давать только чтение?», as
# textproc/manticore): master and the daemons read main.cf
# and master.cf as root, and sendmail and postdrop of any user too (root:wheel
# 0644, as they are); the configuration of a map with a password (mysql: of
# postfix-mysql) is opened by the daemons as root before they drop to mail_owner
# (single_server.c of 3.11.8: pre_init, then chroot_uid), and by proxymap, at the
# first request, as mail_owner (proxymap.c: proxy_map_find), for the maps of
# proxy:, which aZ's servers use: root:postfix 0640. The rc script warns when
# postfix can change the configuration, or a file of a map with a password is
# readable by everyone, with the commands.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	postfix
DISTVERSION=	3.11.8
PORTREVISION=	${AZBSD_STAMP:U0}
PORTEPOCH=	1
CATEGORIES=	mail
MASTER_SITES=	https://postfix-mirror.horus-it.com/postfix-release/ \
		http://ftp.porcupine.org/mirrors/postfix-release/ \
		http://de.postfix.org/ftpmirror/ \
		http://www.artfiles.org/postfix.org/postfix-release/ \
		http://mirror.lhsolutions.nl/postfix-release/ \
		ftp://postfix.mirrors.pair.com/
MASTER_SITES:=	${MASTER_SITES:S|$|official/|}
DIST_SUBDIR=	${PORTNAME}

MAINTAINER=	github@azsupport.com
COMMENT?=	Secure alternative to widely-used Sendmail (of azsupport/ports)
WWW=		https://www.postfix.org/ \
		https://github.com/azsupport/ports

LICENSE=	EPL IPL10
LICENSE_COMB=	multi
LICENSE_NAME_IPL10=	IBM PUBLIC LICENSE VERSION 1.0
LICENSE_FILE=	${WRKSRC}/LICENSE
LICENSE_PERMS_IPL10=	dist-mirror dist-sell pkg-mirror pkg-sell auto-accept

USES=		cpe pkgconfig shebangfix ssl
USE_RC_SUBR=	postfix
USE_SUBMAKE=	yes

SHEBANG_FILES=	auxiliary/qshape/qshape.pl

SCRIPTS_ENV+=	POSTFIX_DEFAULT_MTA="${POSTFIX_DEFAULT_MTA}"
ALL_TARGET=		default

CONFLICTS_INSTALL=	courier-0.* opensmtpd opensmtpd-devel sendmail sendmail-devel \
			postfix-base* postfix-current* postfix-ldap* postfix-mongo* \
			postfix-pgsql* postfix-sasl* postfix-sqlite*
.if ${PKGNAMESUFFIX:U} == "-mysql"
CONFLICTS_INSTALL+=	postfix
.else
CONFLICTS_INSTALL+=	postfix-mysql
.endif

PORTSCOUT=	limit:^3\.11\.

USERS=		postfix
GROUPS=		mail maildrop postfix

OPTIONS_DEFINE=		BDB BLOCKLISTD CDB DOCS EAI INST_BASE LDAP LMDB MONGO \
			MYSQL NIS PCRE2 PGSQL SASL SQLITE TEST TLS TLSRPT
OPTIONS_DEFAULT=	EAI LMDB0 PCRE2 TLS TLSRPT
OPTIONS_RADIO=		LMDBG1 RG1
OPTIONS_RADIO_LMDBG1=	LMDB0 LMDB1
OPTIONS_RADIO_RG1=	SASLKMIT SASLKRB5
.if ${PKGNAMESUFFIX:U} == "-mysql"
OPTIONS_SLAVE=		MYSQL
.endif
OPTIONS_SUB=		yes

BLOCKLISTD_DESC=	Enable blocklistd support
CDB_DESC=		CDB maps lookups
EAI_DESC=		Email Address Internationalization (SMTPUTF8) support
INST_BASE_DESC=		Install into /usr and /etc/postfix
LDAP_DESC=		LDAP maps (uses WITH_OPENLDAP_VER)
LMDB0_DESC=		Use LMDB 0.9 library
LMDB1_DESC=		Use LMDB 1.0 library
LMDBG1_DESC=		LMDB version to use
LMDB_DESC=		LMDB maps
PCRE2_DESC=		Use Perl Compatible Regular Expressions, version 2
RG1_DESC=		Kerberos network authentication protocol type
SASLKMIT_DESC=		If your SASL req. MIT Kerberos5, select this
SASLKRB5_DESC=		If your SASL req. Kerberos5, select this
SASL_DESC=		Cyrus SASL support (Dovecot SASL is always built in)
TEST_DESC=		SMTP/LMTP test server and generator
TLSRPT_DESC=		Enable sending RFC 8460 TLS reports

BDB_USES=			bdb
CDB_LIB_DEPENDS=		libcdb.so:databases/tinycdb
EAI_BUILD_DEPENDS=		${AZBSD_PREFIX}/lib/libicuuc.so:azbsd/icu
EAI_RUN_DEPENDS=		${AZBSD_PREFIX}/lib/libicuuc.so:azbsd/icu
LDAP_USES=			ldap
MONGO_LIB_DEPENDS=		libbson2.so:devel/libbson \
				libmongoc2.so:devel/mongo-c-driver
MYSQL_USES=			mysql
PCRE2_LIB_DEPENDS=		libpcre2-8.so:devel/pcre2
PGSQL_USES=			pgsql
SASLKMIT_LIB_DEPENDS=		libkrb5.so:security/krb5
SASL_LIB_DEPENDS=		libsasl2.so:security/cyrus-sasl2
SQLITE_USES=			sqlite
TLSRPT_LIB_DEPENDS=		libtlsrpt.so:mail/libtlsrpt

.include <bsd.port.options.mk>

.if ${PORT_OPTIONS:MBLOCKLISTD}
.if ${OPSYS} == FreeBSD && ${OSVERSION} < 1500000
EXTRA_PATCHES=	${FILESDIR}/extra-patch-blacklistd
.else
EXTRA_PATCHES=	${FILESDIR}/extra-patch-blocklistd
.endif
.endif

HTML1=		body_checks.5.html bounce.5.html postfix-power.png \
		scache.8.html tlsmgr.8.html

STRIP_LIBEXEC=	anvil bounce cleanup discard dnsblog error flush lmtp local \
		master nbdb_reindexd nqmgr oqmgr pickup pipe postlogd postscreen \
		proxymap qmgr qmqpd scache showq smtp smtpd spawn tlsmgr tlsproxy \
		trivial-rewrite verify virtual

.if !defined(DEBUG)
MAKEFILEFLAGS+=	DEBUG=
.endif

MAKEFILEFLAGS+=	pie=yes CC="${CC}" OPT="${CFLAGS}"

.if defined(TLS) && ${SSL_DEFAULT} == libressl
BROKEN=		error: OpenSSL-1.1.1 is the minimum supported version. LibreSSL is not supported
.endif

.if ${PORT_OPTIONS:MINST_BASE}
PKGNAMESUFFIX:=	-base${PKGNAMESUFFIX:U}
PREFIX=		/usr
ETCDIR=		/etc/postfix
.endif

PLIST_SUB+=	PFETC=${ETCDIR}

# check if mailwrapper supports $LOCALBASE
.if ${OPSYS} == FreeBSD
SUB_LIST+=	MC_PREFIX="${LOCALBASE}" \
		USE_LOCALBASE_MAILER_CONF="yes"
.else
SUB_LIST+=	MC_PREFIX="" \
		USE_LOCALBASE_MAILER_CONF="no"
.endif

.if ${PORT_OPTIONS:MDOCS}
PORTDOCS=	*
READMEDIR=	${DOCSDIR}
.else
READMEDIR=	no
.endif

# dynamic directory location
DAEMONDIR=		${PREFIX}/libexec/postfix
SHLIB_DIRECTORY=	${PREFIX}/lib/postfix
# new proposed location is ETCDIR (see README_FILES/INSTALL)
# keep compatiblity with Postfix 2.6 .. 2.11 and use DAEMOMDIR
META_DIRECTORY=		${DAEMONDIR}

SUB_LIST+=	REQUIRE="${_REQUIRE}"
SUB_FILES+=	mailer.conf.postfix pkg-install pkg-message

POSTFIX_CCARGS+=	-DDEF_CONFIG_DIR=\\\"${ETCDIR}\\\" \
			-DDEF_DAEMON_DIR=\\\"${DAEMONDIR}\\\" \
			-DDEF_META_DIR=\\\"${META_DIRECTORY}\\\" \
			-DDEF_COMMAND_DIR=\\\"${PREFIX}/sbin\\\" \
			-DDEF_SENDMAIL_PATH=\\\"${PREFIX}/sbin/sendmail\\\" \
			-DDEF_NEWALIAS_PATH=\\\"${PREFIX}/bin/newaliases\\\" \
			-DDEF_MAILQ_PATH=\\\"${PREFIX}/bin/mailq\\\" \
			-DDEF_MANPAGE_DIR=\\\"${PREFIX}/share/man\\\" \
			-DDEF_README_DIR=\\\"${READMEDIR}\\\" \
			-DDEF_HTML_DIR=\\\"${READMEDIR}\\\" \
			-DDEF_QUEUE_DIR=\\\"/var/spool/postfix\\\" \
			-DDEF_DATA_DIR=\\\"/var/db/postfix\\\" \
			-DDEF_MAIL_OWNER=\\\"postfix\\\" \
			-DDEF_SGID_GROUP=\\\"maildrop\\\" \
			-Wmissing-prototypes -Wformat -Wno-comment

# the requirement of the rc script: LOGIN and cleanvar alone, without the dovecot and the
# mysql (postfix-mysql) of the official port: postfix works without dovecot (aZ,
# 18.11.2026 21:52: «постфикс же может и работает без довекота»), the database may be on
# another host; the databases start before LOGIN and dovecot before mail, so postfix
# starts after them all the same where they are; slapd, postgresql and ypserv of the
# official port go with LDAP, PGSQL and NIS, off here
_REQUIRE=	LOGIN cleanvar

# always build with Dovecot SASL support, Cyrus is optional
# see Postfix HISTORY 20051222
POSTFIX_CCARGS+=	-DUSE_SASL_AUTH

# Email Address Internationalization (EAI, RFC 6531..6533)
.if ${PORT_OPTIONS:MEAI}
# ICU of azbsd: its headers and libraries alone in a directory of the work
POSTFIX_CCARGS+=	-DHAS_EAI -I${WRKDIR}/azbsd
POSTFIX_AUXLIBS+=	-L${WRKDIR}/azbsd/lib -licuuc -Wl,-rpath,${AZBSD_PREFIX}/lib
.else
POSTFIX_CCARGS+=	-DNO_EAI
.endif

.if ${PORT_OPTIONS:MPCRE2}
DYN_EXT+=		pcre
POSTFIX_CCARGS+=	-DHAS_PCRE=2 -I${LOCALBASE}/include
POSTFIX_DYN_AUXLIBS+=	"AUXLIBS_PCRE=`${LOCALBASE}/bin/pcre2-config --libs8`"
.else
POSTFIX_CCARGS+=	-DNO_PCRE
.endif

.if ${PORT_OPTIONS:MSASL}
POSTFIX_CCARGS+=	-DUSE_CYRUS_SASL -I${LOCALBASE}/include \
			-I${LOCALBASE}/include/sasl
POSTFIX_AUXLIBS+=	-L${LOCALBASE}/lib -lsasl2 -lpam -lcrypt
.else
POSTFIX_CCARGS+=	-DDEF_SERVER_SASL_TYPE=\\\"dovecot\\\"
.endif

.if ${PORT_OPTIONS:MSASLKRB5}
POSTFIX_AUXLIBS+=      -lkrb5 -lcrypto -lcrypt -lcom_err
.if ${OPSYS} == FreeBSD && ${OSVERSION} < 1500000
POSTFIX_AUXLIBS+=      -lasn1 -lhx509 -lroken
.endif
.endif

.if ${PORT_OPTIONS:MSASLKMIT}
POSTFIX_AUXLIBS+=	-Wl,--rpath,$${KRB5_HOME:-${LOCALBASE}}/lib -lkrb5 \
			-lcrypto -lcrypt -lcom_err
.endif

.if ${PORT_OPTIONS:MTLS}
POSTFIX_CCARGS+=	-DUSE_TLS -I${OPENSSLINC}
# XXX LDFLAGS possible breaks dynamic building
POSTFIX_AUXLIBS+=	-L${OPENSSLLIB} ${LDFLAGS} -lssl -lcrypto
.else
POSTFIX_CCARGS+=	-DNO_TLS
.endif

.if ${PORT_OPTIONS:MTLSRPT}
POSTFIX_CCARGS+=	-DUSE_TLSRPT `pkg-config --cflags libtlsrpt`
POSTFIX_AUXLIBS+=	`pkg-config --libs libtlsrpt`
.endif

.if ${PORT_OPTIONS:MBDB}
POSTFIX_CCARGS+=	-I${BDB_INCLUDE_DIR}
POSTFIX_AUXLIBS+=	-L${BDB_LIB_DIR} -l${BDB_LIB_NAME}
.endif

.if ${PORT_OPTIONS:MBLOCKLISTD}
. if ${OPSYS} == FreeBSD
.  if ${OSVERSION} < 1500000
POSTFIX_AUXLIBS+=	-lblacklist
.  else
POSTFIX_AUXLIBS+=	-lblocklist
.  endif
. else
IGNORE=		blocklistd is only supported on FreeBSD
. endif
.endif

.if ${PORT_OPTIONS:MMONGO}
DYN_EXT+=		mongodb
POSTFIX_CCARGS+=	-DHAS_MONGODB `pkg-config --cflags mongoc2`
POSTFIX_DYN_AUXLIBS+=	"AUXLIBS_MONGODB=`pkg-config --libs mongoc2`"
.endif

.if ${PORT_OPTIONS:MMYSQL}
DYN_EXT+=		mysql
POSTFIX_CCARGS+=	-DHAS_MYSQL -I${LOCALBASE}/include/mysql
POSTFIX_DYN_AUXLIBS+=	"AUXLIBS_MYSQL=-L${LOCALBASE}/lib/mysql -lmysqlclient -lz -lm"
.endif

.if ${PORT_OPTIONS:MPGSQL}
DYN_EXT+=		pgsql
POSTFIX_CCARGS+=	-DHAS_PGSQL `pkg-config --cflags libpq`
POSTFIX_DYN_AUXLIBS+=	"AUXLIBS_PGSQL=`pkg-config --libs libpq`"
.endif

.if ${PORT_OPTIONS:MSQLITE}
DYN_EXT+=		sqlite
POSTFIX_CCARGS+=	-DHAS_SQLITE `pkg-config --cflags sqlite3`
POSTFIX_DYN_AUXLIBS+=	"AUXLIBS_SQLITE=`pkg-config --libs sqlite3`"
.endif

.if ${PORT_OPTIONS:MLDAP}
DYN_EXT+=		ldap
POSTFIX_CCARGS+=	-DHAS_LDAP `pkg-config --cflags ldap` \
			-I${LOCALBASE}/include/sasl -DUSE_LDAP_SASL
POSTFIX_DYN_AUXLIBS+=	"AUXLIBS_LDAP=`pkg-config --libs ldap`"
.endif

.if ${PORT_OPTIONS:MCDB}
DYN_EXT+=		cdb
POSTFIX_CCARGS+=	-DHAS_CDB `pkg-config --cflags libcdb`
POSTFIX_DYN_AUXLIBS+=	"AUXLIBS_CDB=`pkg-config --libs libcdb`"
.endif

.if ${PORT_OPTIONS:MNIS}
POSTFIX_CCARGS+=	-DHAS_NIS
.endif

.if ${PORT_OPTIONS:MTEST}
BINTEST=	qmqp-sink qmqp-source smtp-sink smtp-source
MANTEST=	qmqp-sink.1 qmqp-source.1 smtp-sink.1 smtp-source.1
.endif

.if ${PORT_OPTIONS:MLMDB}
.  if ${PORT_OPTIONS:MLMDB1}
LIB_DEPENDS+=	liblmdb.so:databases/lmdb
LMDB_PKG=	lmdb
.  else
LIB_DEPENDS+=	liblmdb0.so:databases/lmdb0
LMDB_PKG=	lmdb0
.  endif
DYN_EXT+=		lmdb
POSTFIX_CCARGS+=	-DHAS_LMDB `pkg-config --cflags ${LMDB_PKG}`
POSTFIX_DYN_AUXLIBS+=	"AUXLIBS_LMDB=`pkg-config --libs ${LMDB_PKG}`"
.endif

# sed script for files in ${WRKSRC}/README_FILES ${WRKSRC}/conf ${WRKSRC}/man
REINPLACE=	s!^PATH=.*!PATH=/bin:/sbin:/usr/bin:/usr/sbin:${PREFIX}/bin:${PREFIX}/sbin!;\
		s!(_directory = )/usr/!\1${PREFIX}/!g;\
		s!^(data_directory = /var/)lib/!\1db/!g;\
		s!^\#(mynetworks_style = host)!\1!g;\
		s!^(sendmail_path =)!\1 ${PREFIX}/sbin/sendmail!g;\
		s!^(newaliases_path =)!\1 ${PREFIX}/bin/newaliases!g;\
		s!^(mailq_path =)!\1 ${PREFIX}/bin/mailq!g;\
		s!^(setgid_group =)!\1 maildrop!g;\
		s!^(manpage_directory =)!\1 ${PREFIX}/share/man!g;\
		s!^((html|readme)_directory =)!\1 ${READMEDIR}!g;\
		\!^\#alias_database = dbm:/etc/mail/aliases$$!d;\
		s!(:|= )/etc/postfix!\1$$config_directory!g;\
		s!/etc/postfix!${ETCDIR}!g;\
		s!^(sample_directory =)!\1 ${ETCDIR}!g;\
		s!($$config_directory/(access|aliases|canonical|generic|header_checks|relocated|transport|virtual):f:root:-:644:)p1!\1o!;

post-patch:
.if ${PORT_OPTIONS:MSASL} && ! ${PORT_OPTIONS:MMYSQL} && exists(${LOCALBASE}/lib/libsasl2.a)
	@if /usr/bin/nm ${LOCALBASE}/lib/libsasl2.a | ${GREP} -wq "mysql_init"; then \
		${ECHO_MSG}; \
		${ECHO_MSG} "Your SASL library is compiled with MYSQL"; \
		${ECHO_MSG} "If you use MYSQL in ${PORTNAME} consider CTRL+C and"; \
		${ECHO_MSG} "select MYSQL OPTION in config menu."; \
		${ECHO_MSG} "# make clean config"; \
		${ECHO_MSG}; \
		sleep 5; \
	fi
.endif

	@${ECHO_CMD} '<HTML><BODY>See <A HREF="header_checks.5.html">header_checks.5.html</A></BODY></HTML>' \
		> ${WRKSRC}/html/body_checks.5.html
	@${REINPLACE_CMD} -E -e 's!^(#define DEF_SGID_GROUP[^"]+)"postdrop"$$!\1"maildrop"!' \
		${WRKSRC}/src/global/mail_params.h
	@${FIND} -X ${WRKSRC}/README_FILES ${WRKSRC}/conf ${WRKSRC}/man \
		-type f -a ! \( -name INSTALL -o -name aliases \) | ${XARGS} \
		${REINPLACE_CMD} -i '' -E -e '${REINPLACE}'

.if ${PORT_OPTIONS:MDOCS}
.for f in ${HTML1}
	@${ECHO_CMD} '$$html_directory/$f:f:root:-:644' \
		>> ${WRKSRC}/conf/postfix-files
.endfor
.endif
	@${ECHO_CMD} '$$manpage_directory/man1/posttls-finger.1:f:root:-:644' \
		>> ${WRKSRC}/conf/postfix-files
	@${ECHO_CMD} '$$command_directory/posttls-finger:f:root:-:755' \
		>> ${WRKSRC}/conf/postfix-files

# makedefs takes EAI only when pkg-config gives it icu-uc and icu-i18n and a test of
# uidna_openUTS46() built with them runs, else -DNO_EAI (run 43714775412:
# smtputf8_enable = no): .pc files of their own for the headers and libraries of azbsd
# in the work, with the run path /usr/local/azbsd/lib
pre-configure-EAI-on:
	@${MKDIR} ${WRKDIR}/azbsd/lib ${WRKDIR}/azbsd/pc
	@${LN} -sfh ${AZBSD_PREFIX}/include/unicode ${WRKDIR}/azbsd/unicode
	@${LN} -sf ${AZBSD_PREFIX}/lib/libicuuc.so ${AZBSD_PREFIX}/lib/libicui18n.so ${AZBSD_PREFIX}/lib/libicudata.so ${WRKDIR}/azbsd/lib/
	@v=$$(${SED} -n 's/^Version: *//p' ${AZBSD_PREFIX}/lib/pkgconfig/icu-uc.pc); \
	${PRINTF} 'Name: icu-uc\nDescription: ICU of azbsd\nVersion: %s\nCflags: -I${WRKDIR}/azbsd\nLibs: -L${WRKDIR}/azbsd/lib -Wl,-rpath,${AZBSD_PREFIX}/lib -licuuc -licudata\n' "$$v" > ${WRKDIR}/azbsd/pc/icu-uc.pc; \
	${PRINTF} 'Name: icu-i18n\nDescription: ICU of azbsd\nVersion: %s\nRequires: icu-uc\nLibs: -licui18n\n' "$$v" > ${WRKDIR}/azbsd/pc/icu-i18n.pc

# PLUGIN_LD: the maps of dynamicmaps (lib/postfix/postfix-pcre.so, postfix-mysql.so) are
# linked by "$(PLUGIN_LD) $(SHLIB_RPATH)" with their AUXLIBS_<map> alone (src/global/Makefile.in),
# not AUXLIBS, which has the LDFLAGS of the framework for the programs and libpostfix-*.so:
# they had RELRO (the default of ld.lld) and no BIND_NOW (tests/ports/hardening of
# azsupport/azsupport, 12.12.2026); here the PLUGIN_LD of makedefs with those LDFLAGS (no -pie,
# for programs), which post-configure checks in the Makefile of src/global
do-configure:
	${SETENV} PKG_CONFIG_LIBDIR=${WRKDIR}/azbsd/pc:${LOCALBASE}/libdata/pkgconfig:/usr/libdata/pkgconfig \
	${MAKE} -C ${WRKSRC} -f Makefile.init makefiles \
	${MAKEFILEFLAGS} CCARGS="${POSTFIX_CCARGS}" \
	shared=yes shlib_directory=${SHLIB_DIRECTORY} \
	dynamicmaps=yes \
	PLUGIN_LD="${CC} -shared ${LDFLAGS:N-pie}" \
	${POSTFIX_DYN_AUXLIBS} \
	AUXLIBS="${POSTFIX_AUXLIBS}"

post-configure:
	@${GREP} -q '^PLUGIN_LD.*-znow' ${WRKSRC}/src/global/Makefile || \
		{ ${ECHO_MSG} "src/global/Makefile: PLUGIN_LD without -znow: $$(${GREP} '^PLUGIN_LD' ${WRKSRC}/src/global/Makefile)"; ${FALSE}; }

pre-install-INST_BASE-on:
	${MKDIR} ${STAGEDIR}/etc/rc.d

do-install:
	${MAKE} -C ${WRKSRC} non-interactive-package \
		install_root=${STAGEDIR} tempdir=${WRKDIR} \
		shlib_directory=${SHLIB_DIRECTORY} \
		config_directory=${ETCDIR} \
		command_directory=${PREFIX}/sbin \
		daemon_directory=${DAEMONDIR} \
		meta_directory=${META_DIRECTORY} \
		html_directory=${READMEDIR} \
		mailq_path=${PREFIX}/bin/mailq \
		manpage_directory=${PREFIX}/share/man \
		newaliases_path=${PREFIX}/bin/newaliases \
		readme_directory=${READMEDIR} \
		sendmail_path=${PREFIX}/sbin/sendmail

	${INSTALL_SCRIPT} ${WRKSRC}/auxiliary/rmail/rmail ${STAGEDIR}${PREFIX}/bin/rmail
	${INSTALL_SCRIPT} ${WRKSRC}/auxiliary/qshape/qshape.pl ${STAGEDIR}${PREFIX}/bin/qshape
	${INSTALL_MAN} ${WRKSRC}/man/man1/qshape.1 ${STAGEDIR}${PREFIX}/share/man/man1

# == do not overwrite existing config
	${MV} ${STAGEDIR}${ETCDIR}/main.cf ${STAGEDIR}${ETCDIR}/main.cf.sample
	${MV} ${STAGEDIR}${ETCDIR}/master.cf ${STAGEDIR}${ETCDIR}/master.cf.sample
	${MKDIR} ${STAGEDIR}${DATADIR}
	${INSTALL_DATA} ${WRKDIR}/mailer.conf.postfix ${STAGEDIR}${DATADIR}
.for SAMPLEFILE in access aliases canonical generic header_checks relocated transport virtual
	${MV} ${STAGEDIR}${ETCDIR}/${SAMPLEFILE} ${STAGEDIR}${ETCDIR}/${SAMPLEFILE}.sample
.endfor

# == chop dynamicmaps.cf entries into dedicated .cf files
# for future sub-packages support
.for f in ${DYN_EXT}
# adjust dynamicmaps.cf
	${GREP} -e "^#" -e "^${f}" ${STAGEDIR}${META_DIRECTORY}/dynamicmaps.cf \
		> ${STAGEDIR}${META_DIRECTORY}/dynamicmaps.cf.d/${f}.cf && \
		${SED} -i '' -e '/${f}/d' ${STAGEDIR}${META_DIRECTORY}/dynamicmaps.cf

# adjust / generate postfix-files for dynamic modules
	${SED} -i '' -e '/postfix-${f}.so/d' ${STAGEDIR}${META_DIRECTORY}/postfix-files && \
	${PRINTF} '# Do not edit this file.\
		\n$$shlib_directory/postfix-${f}.so:f:root:-:755\
		\n$$meta_directory/postfix-files.d/${f}-files:f:root:-:644\
		\n$$meta_directory/dynamicmaps.cf.d/${f}.cf:f:root:-:644\n' \
		> ${STAGEDIR}${META_DIRECTORY}/postfix-files.d/${f}-files
.endfor

# Fix compressed man pages and strip executables
	${SED} -i '' -E -e "s|(man[158]/.*.[158]):|\1.gz:|g" ${STAGEDIR}${META_DIRECTORY}/postfix-files
# Without DOCS, no entries of readme_directory and html_directory in postfix-files
# (aZ, 19.11.2026: «мы же без DOC собираем»): the "postfix set-permissions" of the
# package script touches no docs whatever main.cf names there (the main.cf of a package
# with the docs: chown of /usr/local/share/doc/postfix failed, no such directory)
.if !${PORT_OPTIONS:MDOCS}
	${SED} -i '' -e '/^\$$readme_directory/d' -e '/^\$$html_directory/d' \
		${STAGEDIR}${META_DIRECTORY}/postfix-files
.endif
# No manual pages in our packages (Mk/bsd.overlay.mk, azbsd-no-docs), so no entries of
# manpage_directory in postfix-files either (aZ, 20.11.2026): the "postfix set-permissions"
# of the package script chowned $manpage_directory/man1/mailq.1.gz of the main.cf of the
# server (/usr/local/man of an older main.cf: "No such file or directory")
	${SED} -i '' -e '/^\$$manpage_directory/d' ${STAGEDIR}${META_DIRECTORY}/postfix-files
	-@${STRIP_CMD} ${STRIP_LIBEXEC:S|^|${STAGEDIR}${DAEMONDIR}/|}
	-@${STRIP_CMD} ${STAGEDIR}${PREFIX}/sbin/*
	-@${STRIP_CMD} ${STAGEDIR}${SHLIB_DIRECTORY}/*.so

do-install-TEST-on:
	${INSTALL_PROGRAM} ${BINTEST:S|^|${WRKSRC}/bin/|} ${STAGEDIR}${PREFIX}/bin
	${INSTALL_MAN} ${MANTEST:S|^|${WRKSRC}/man/man1/|} ${STAGEDIR}${PREFIX}/share/man/man1

.include <bsd.port.mk>
