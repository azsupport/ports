# databases/mariadb1011-server: the MariaDB 10.11 of azsupport/ports in the place
# of the official databases/mariadb1011-server and, by its slave port
# databases/mariadb1011-client, of the official client (aZ, 10.11.2026). The
# official port with aZ's options: of the server's only InnoDB, without GSSAPI,
# AWS key management, CONNECT with ODBC and XML, HashiCorp Vault, wsrep, LZO,
# Snappy, ColumnStore, Mroonga, OQGraph, RocksDB, S3, SphinxSE, Spider, ZeroMQ,
# MsgPack and the docs; the client without GSSAPI. The libraries of our ports, as
# shared ones (aZ, 10.11.2026: our ports link each other's shared libraries): PCRE2
# of devel/pcre2, lz4 (the compression provider provider_lz4) of archivers/liblz4, zstd (that
# of the client library) of archivers/zstd (aZ, 12.12.2026 20:04 and 23:10) and the
# OpenSSL of security/openssl (USES=ssl, DEFAULT_VERSIONS ssl=openssl; aZ, 12.12.2026: ports
# of their own, everything of ours that needs SSL on it), fmt of azbsd (devel/libfmt of
# this tree, header-only); of the base system: zlib (MariaDB would take its own
# copy: WITH_ZLIB=system), libedit (the line editing of the client: not the GNU readline of
# azbsd (devel/readline of this tree), which bash, psql and the tools of BIND take since
# 12.12.2026, aZ 23:54:
# MariaDB is GPLv2 only and GNU readline 6 and later GPLv3, so cmake/readline.cmake of
# MariaDB takes such a readline only when the build is marked not for distribution
# (NOT_FOR_DISTRIBUTION), and a package built so may not be published), ncurses,
# libwrap, PAM, bzip2 and lzma (their providers). The official one takes libfmt,
# liblz4, pcre2, zstd, libedit, libiconv and readline (the client) of the ports. Their
# headers alone in a directory of the work (pre-configure: no other header of
# /usr/local is seen), pkg-config only that and the base system. The
# socket /tmp/mysql.sock (MARIADB_SOCKET) compiled into the server and the client
# library and in the sample configurations (aZ: /tmp is a memory disk on his
# servers, tmpmfs), instead of /var/run/mysql/mysql.sock of the official one; the
# PID file stays in /var/run/mysql. 10.11.20 ahead of the official 10.11.19 (aZ,
# 16.11.2026): MDEV-42025 (before the authentication, the database name of
# CLIENT_CONNECT_WITH_DB without a limit of its length), MDEV-41432 (CONVERT TABLE ...
# TO PARTITION without the check of privileges), MDEV-40374, the crashes MDEV-40847,
# MDEV-33843 and MDEV-41258, the fixes of the CONNECT engine; its Connector/C
# (dfe23ed) has the fix of CONC-821 (ead038d), whose patch 10.11.19 needed; the test
# plugins plugin_name_ascii and plugin_name_non_ascii are new; the PAM module of the
# test suite (lib/mysql/plugin/test_pam_modules/pam_mariadb_mtr.so) is installed only
# with INSTALL_MYSQLTESTDIR since 10.11.20 (plugin/auth_pam/testing/CMakeLists.txt),
# which this port leaves empty, so it is out of the plist.
# The configuration root's (aZ, 08.12.2026 15:41: «почему бы не делать рута
# владельцем, а группой юзера программы давать только чтение?», as
# textproc/manticore): the rc script runs mariadbd-safe, and so mariadbd, as
# mysql_user (rc.subr), which reads the configuration; the files of the server
# alone in conf.d, server.cnf.sample and spider.cnf.sample, and so the configuration
# pkg makes of them, s3.cnf, hashicorp_key_management.cnf, wsrep.cnf.sample, the
# provider_*.cnf and enable_encryption.preset, root:mysql 0640 (root:wheel 0644 until
# then; aZ, 08.12.2026 17:27); my.cnf, conf.d/client.cnf and conf.d/mysql-clients.cnf,
# which every user's client reads, stay root:wheel 0644 (a client passes over a file of
# !includedir it cannot read: mysys/my_default.c of 10.11). pkg changes no configuration installed before: the rc
# script warns when mysql can change any of it, with the commands.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME?=	mariadb
PORTVERSION=	10.11.20
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	databases
MASTER_SITES=	\
		https://ftp.nluug.nl/db/${SITESDIR}/ \
		https://mirror.nodesdirect.com/${SITESDIR}/ \
		https://mirror.one.com/${SITESDIR}/ \
		https://ftp.icm.edu.pl/pub/unix/database/${SITESDIR}/ \
		https://mirror.truenetwork.ru/${SITESDIR}/ \
		https://mirrors.aliyun.com/${SITESDIR}/ \
		https://ftp.ubuntu-tw.org/mirror/${SITESDIR}/ \
		https://mirror.kku.ac.th/${SITESDIR}/ \
		https://espejito.fder.edu.uy/${SITESDIR}/ \
		https://ftp.osuosl.org/pub/${SITESDIR}/ \
		https://downloads.mariadb.org/rest-api/mariadb/${PORTVERSION}/
PKGNAMESUFFIX?=	1011-server

MAINTAINER=	github@azsupport.com
COMMENT?=	Multithreaded SQL database (server, of azsupport/ports)
WWW=		https://mariadb.org/ \
		https://github.com/azsupport/ports

LICENSE=	GPLv2
LICENSE_FILE=	${WRKSRC}/COPYING

#EXPIRATION_DATE=	2028-02-01

# fmt of azbsd (its headers: devel/libfmt of this tree), to build; PCRE2 of devel/pcre2,
# lz4 of archivers/liblz4, zstd of archivers/zstd
BUILD_DEPENDS+=	${LOCALBASE}/lib/libfmt.so:devel/libfmt
LIB_DEPENDS+=	liblz4.so:archivers/liblz4 \
		libpcre2-8.so:devel/pcre2 \
		libzstd.so:archivers/zstd

# no -L/usr/local/lib of the official port: cmake/os/FreeBSD.cmake of MariaDB has it; no
# run path (until 14.12.2026 that of the libraries of azbsd, /usr/local/azbsd/lib)
# PIE (26.11.2026, readelf: 24 programs of the server, 15 of the client EXEC):
# Mk/Features/pie.mk gives a cmake port -DCMAKE_POSITION_INDEPENDENT_CODE alone, and
# CMake links a program with -pie only after check_pie_supported() under the policy
# CMP0083 (cmLocalGenerator.cxx); so the flags pie.mk gives the other ports, in the flags
# of every check of cmake (try_compile) too: -fPIE -fPIC and -pie (the driver leaves -pie
# out with -shared); checked by tools/hardening-check.sh after the install
CFLAGS+=	-fPIE -fPIC
CXXFLAGS+=	-fPIE -fPIC
LDFLAGS+=	-pie

# no iconv:translit of the official one: GNU libiconv of the ports, which only
# the CONNECT engine linked, by the ICONV_LIBRARY that USES=iconv gives cmake
# (nothing of MariaDB uses it: Connector/C has WITH_ICONV off)
USES=		bison:build cmake:insource compiler:c++11-lib cpe ncurses pkgconfig shebangfix ssl

SUB_FILES=	pkg-message
PKGMESSAGE=	${WRKDIR}/pkg-message

USE_LDCONFIG=	${PREFIX}/lib/mysql
SHEBANG_FILES=	scripts/*.sh support-files/*.sh
SITESDIR=	mariadb/mariadb-${PORTVERSION}/source
DOCSDIR=	${PREFIX}/share/doc/mysql

MARIADB_USER?=		mysql
MARIADB_GROUP?=		mysql
MARIADB_DBDIR?=		/var/db/mysql
MARIADB_RUNDIR?=	/var/run/mysql
MARIADB_SOCK?=		mysql.sock
# the socket of the server and the default of the clients (aZ, 10.11.2026)
MARIADB_SOCKET?=	/tmp/mysql.sock
MARIADB_LOGDIR?=	/var/log/mysql

USERS=			${MARIADB_USER}
GROUPS=			${MARIADB_GROUP}

OPTIONS_SINGLE=		GSSAPI
OPTIONS_SINGLE_GSSAPI=	GSSAPI_BASE GSSAPI_HEIMDAL GSSAPI_MIT GSSAPI_NONE
# the options of aZ: no GSSAPI; of the server's only InnoDB (10.11.2026)
OPTIONS_DEFAULT=	GSSAPI_NONE

.if ${PKGNAMESUFFIX:M*-server}
# MySQL-Server options
OPTIONS_DEFAULT+=	INNOBASE
OPTIONS_GROUP=		COMPRESSION ENGINES GROONGA
OPTIONS_DEFINE=		AWS_KEY_MGMT CONNECT_EXTRA DOCS HASHICORP_VAULT
OPTIONS_DEFINE_amd64=	WSREP
OPTIONS_DEFINE_aarch64=	WSREP
OPTIONS_DEFINE_powerpc64le=	WSREP
OPTIONS_DEFINE_powerpc64=	WSREP
OPTIONS_DEFINE_riscv64=	WSREP
OPTIONS_GROUP_COMPRESSION=	LZO SNAPPY
OPTIONS_GROUP_ENGINES=	COLUMNSTORE INNOBASE MROONGA OQGRAPH ROCKSDB S3 SPHINX SPIDER
OPTIONS_GROUP_GROONGA=	ZMQ MSGPACK
OPTIONS_EXCLUDE_i386=	ROCKSDB

AWS_KEY_MGMT_DESC=	AWS Encryption Key Management Plugin
COLUMNSTORE_DESC=	Columnar storage egine
CONNECT_EXTRA_DESC=	Enable ODBC and XML in CONNECT engine
COMPRESSION_DESC=	Optional page compression
ENGINES_DESC=	Optional MariaDB storage engines
GROONGA_DESC=	Optional Mroonga features
HASHICORP_VAULT_DESC=	Enable HashiCorp vault key-storage plugin
INNOBASE_DESC=	InnoDB default engine
MROONGA_DESC=	Mroonga Full Text Search engine
MSGPACK_DESC=	MsgPack support
OQGRAPH_DESC=	Open Query Graph Computation engine
ROCKSDB_DESC=	RocksDB LSM engine
S3_DESC=	S3 storage engine (Gamma)
SPHINX_DESC=	SphinxSE engine
SPIDER_DESC=	Partitioning and XA-transactions engine
WSREP_DESC=	Build wsrep clustering
ZMQ_DESC=	ZeroMQ support
.endif

CMAKE_ARGS+=	-DCMAKE_PREFIX_PATH=${PREFIX} \
		-DINSTALL_DOCDIR="share/doc/mysql" \
		-DINSTALL_DOCREADMEDIR="share/doc/mysql" \
		-DINSTALL_INFODIR="info" \
		-DINSTALL_LIBDIR="lib/mysql" \
		-DINSTALL_MANDIR="share/man" \
		-DINSTALL_MYSQLDATADIR="${MARIADB_DBDIR}" \
		-DINSTALL_MYSQLSHAREDIR="share/mysql" \
		-DINSTALL_MYSQLTESTDIR= \
		-DINSTALL_PLUGINDIR="lib/mysql/plugin" \
		-DINSTALL_SBINDIR="libexec" \
		-DINSTALL_SCRIPTDIR="bin" \
		-DINSTALL_SQLBENCHDIR= \
		-DINSTALL_SUPPORTFILESDIR="share/mysql" \
		-DINSTALL_SYSCONFDIR="${ETCDIR}" \
		-DINSTALL_SYSCONF2DIR="${ETCDIR}/conf.d" \
		-DINSTALL_UNIX_ADDRDIR="${MARIADB_SOCKET}" \
		-DWITH_PCRE=system \
		-DPCRE_LIBRARY_DIRS=${WRKDIR}/azbsd/lib \
		-DWITH_LIBFMT=system \
		-DLIBFMT_INCLUDE_DIR=${WRKDIR}/azbsd/include \
		-DHAVE_SYSTEM_LIBFMT=yes \
		-DLZ4_INCLUDE_DIRS=${WRKDIR}/azbsd/include \
		-DLZ4_LIBRARIES=${LOCALBASE}/lib/liblz4.so \
		-DZSTD_INCLUDE_DIRS=${WRKDIR}/azbsd/include \
		-DZSTD_LIBRARIES=${LOCALBASE}/lib/libzstd.so \
		-DWITH_ZLIB=system \
		-DLIBEDIT_INCLUDE_DIR=/usr/include/edit/readline \
		-DLIBEDIT_LIBRARY=/usr/lib/libedit.so \
		-DWITH_SSL="${OPENSSLBASE}" \
		-DGRN_WITH_LZ4=ON -DWITH_INNODB_LZ4=ON -DWITH_ROCKSDB_LZ4=ON \
		-DCURSES_CURSES_LIBRARY="/usr/lib/libcurses.so" \
		-DCURSES_FORM_LIBRARY="/usr/lib/libform.so" \
		-DCURSES_CURSES_LIBRARY="/usr/lib/libncurses.so" \
		-DKRB5_CONFIG="${KRB5CONFIG}" \
		-DCURSES_NCURSES_LIBRARY="${NCURSESLIB}/libncurses.so" \
		-DCOMPILATION_COMMENT="azsupport/ports" \
		-DPLUGIN_AUTH_TEST_PLUGIN=NO
# CONNECT without JDBC too (the JNI of a Java, were one on the build machine)
CMAKE_OFF+=	CONC_WITH_UNIT_TESTS CONNECT_WITH_JDBC CONNECT_WITH_MONGO WITH_UNIT_TESTS
CMAKE_ON+=	WITH_LIBWRAP WITHOUT_DOCS
DISABLED_PLUGINS+=	AUTH_TEST_PLUGIN DAEMON_EXAMPLE DIALOG_EXAMPLES \
		EXAMPLE EXAMPLE_KEY_MANAGEMENT FTEXAMPLE

DATADIR=	${PREFIX}/share/mysql
ETCDIR=		${PREFIX}/etc/mysql

CONFLICTS_INSTALL=	mariadb10[0-57-9]-${PKGNAMESUFFIX:C/^[0-9]*-//}-* \
			mysql[0-9]*-${PKGNAMESUFFIX:C/^[0-9]*-//}-* \
			mysqlwsrep* \
			percona[0-9]*-${PKGNAMESUFFIX:C/^[0-9]*-//}-* \
			mytop

FASTMTX_CMAKE_BOOL=	WITH_FAST_MUTEXES
GSSAPI_BASE_USES=	gssapi
GSSAPI_HEIMDAL_USES=	gssapi:heimdal
GSSAPI_MIT_USES=	gssapi:mit
GSSAPI_NONE_CMAKE_ON=	-DPLUGIN_AUTH_GSSAPI_CLIENT=OFF
OPTIONS_SUB=		yes
SUB_LIST+=	MARIADB_RUNDIR="${MARIADB_RUNDIR}" \
		MARIADB_SOCK="${MARIADB_SOCK}" \
		MARIADB_SOCKET="${MARIADB_SOCKET}"
# pkg-config: the directory of the work and the base system only
CONFIGURE_ENV+=	PKG_CONFIG_LIBDIR=${WRKDIR}/azbsd/pkgconfig:/usr/libdata/pkgconfig

.if ${PKGNAMESUFFIX:M*-client}
# MySQL-Client part
CMAKE_ON+=	CONC_WITH_MYSQLCOMPAT WITHOUT_SERVER
CMAKE_OFF+=	WITH_WSREP
USE_LDCONFIG=	${PREFIX}/lib/mysql
SUB_FILES+=	my.cnf.sample client.cnf.sample

.else # ! ${PKGNAMESUFFIX:M*-client}
# MySQL-Server part
USES+=		mysql:1011m

USE_LDCONFIG+=	${PREFIX}/lib/mysql/plugin
USE_RC_SUBR=	mysql-server

CMAKE_ON+=	CMAKE_SKIP_BUILD_RPATH WITH_EMBEDDED_SERVER
CMAKE_OFF+=	WITH_CLIENT
SUB_FILES+=	server.cnf.sample
SUB_LIST+=	MARIADB_DBDIR="${MARIADB_DBDIR}" \
		MARIADB_LOGDIR="${MARIADB_LOGDIR}" \
		MARIADB_USER="${MARIADB_USER}"
PLIST_SUB+=	MARIADB_LOGDIR="${MARIADB_LOGDIR}" \
		MARIADB_USER="${MARIADB_USER}" \
		MARIADB_GROUP="${MARIADB_GROUP}"

.for ENGINE in ${OPTIONS_GROUP_ENGINES:NINNOBASE}
${ENGINE}_CMAKE_OFF=	-DPLUGIN_${ENGINE}=NO
${ENGINE}_CMAKE_ON=	-DPLUGIN_${ENGINE}=DYNAMIC
.endfor
AWS_KEY_MGMT_CMAKE_ON=	-DPLUGIN_AWS_KEY_MANAGEMENT=ON
INNOBASE_VARS_OFF=	disabled_plugins+=INNOBASE
COLUMNSTORE_BROKEN=	ColumnStore engine build failure "fatal error: 'sys/prctl.h' file not found"
CONNECT_EXTRA_LIB_DEPENDS=	libodbc.so:databases/unixODBC
CONNECT_EXTRA_USE=		gnome=libxml2
CONNECT_EXTRA_USES=		gnome
CONNECT_EXTRA_CMAKE_BOOL=	CONNECT_WITH_LIBXML2 CONNECT_WITH_ODBC
GSSAPI_NONE_VARS=	disabled_plugins+=AUTH_GSSAPI
HASHICORP_VAULT_CMAKE_OFF=	-DPLUGIN_HASHICORP_KEY_MANAGEMENT=NO
HASHICORP_VAULT_LIB_DEPENDS=	libcurl.so:ftp/curl
LZO_CMAKE_ON=		-DWITH_INNODB_LZO=ON
LZO_CMAKE_OFF=		-DWITH_INNODB_LZO=OFF
LZO_LIB_DEPENDS=	liblzo2.so:archivers/lzo2
MSGPACK_LIB_DEPENDS=	libmsgpackc.so:devel/msgpack-c
OQGRAPH_LIB_DEPENDS=	libboost_thread.so:devel/boost-libs \
			libJudy.so:devel/judy
ROCKSDB_BROKEN=		RocksDB engine build failyure "jemalloc_helper.h:65:61: error: use of undeclared identifier 'nothrow'; did you mean 'std::nothrow'?"
ROCKSDB_USES=		python
ROCKSDB_CMAKE_ON=	-DPYTHON_SHEBANG=${PYTHON_CMD} -DWITH_ROCKSDB_zstd=ON
S3_LIB_DEPENDS=		libcurl.so:ftp/curl
SNAPPY_CMAKE_ON=	-DWITH_INNODB_SNAPPY=ON  -DWITH_ROCKSDB_snappy=ON
SNAPPY_CMAKE_OFF=	-DWITH_INNODB_SNAPPY=OFF -DWITH_ROCKSDB_snappy=OFF
SNAPPY_LIB_DEPENDS=	libsnappy.so:archivers/snappy
WSREP_CMAKE_BOOL=	WITH_WSREP
WSREP_LIB_DEPENDS=	libgalera.so:databases/galera26
WSREP_RUN_DEPENDS=	bash:shells/bash \
			rsync:net/rsync \
			#stunnel:security/stunnel
WSREP_SHEBANG_FILES=	bin/wsrep_sst_rsync
ZMQ_LIB_DEPENDS=	libzmq.so:net/libzmq4

.for PLUGIN in ${DISABLED_PLUGINS}
CMAKE_ARGS+=		-DPLUGIN_${PLUGIN}=NO
.endfor

.endif # ${PKGNAMESUFFIX:M*-client}

.include <bsd.port.options.mk>

.if ${OPSYS} == FreeBSD
SUB_LIST+=	LEGACY_LIMITS="@comment " MODERN_LIMITS=""
.else
SUB_LIST+=	LEGACY_LIMITS="" MODERN_LIMITS="@comment "
.endif

.if ${SSL_DEFAULT} != base && ${PORT_OPTIONS:MGSSAPI_BASE}
GSSAPI_BASE_IGNORE=	GSSAPI_BASE is not compatible with OpenSSL from ports. Use other GSSAPI options or OpenSSL from base system
.endif

.if ${SSL_DEFAULT:Mlibressl*}
CFLAGS+=	-Wno-incompatible-function-pointer-types
.warning HELLO FROM MAKE LIBRESSL
.endif

.if ${ARCH} != amd64 && ${ARCH} != aarch64
PLIST_SUB+=	WSREP="@comment "
.endif

post-patch:
.if ${OPSYS} == DragonFly
	${CP} ${WRKSRC}/cmake/os/FreeBSD.cmake \
		${WRKSRC}/cmake/os/DragonFly.cmake
.endif

# the headers of fmt, lz4, zstd and devel/pcre2 MariaDB takes, alone in a directory of the
# work (LIBFMT_INCLUDE_DIR, LZ4_INCLUDE_DIRS, ZSTD_INCLUDE_DIRS above), PCRE2 with
# its libraries and a .pc of its own there (cmake/pcre.cmake takes the include
# directory pkg-config gives; MariaDB links -lpcre2-8 with -L/usr/local/lib)
pre-configure:
	@${MKDIR} ${WRKDIR}/azbsd/include ${WRKDIR}/azbsd/lib ${WRKDIR}/azbsd/pkgconfig
	@${LN} -sf ${LOCALBASE}/include/fmt ${LOCALBASE}/include/lz4.h \
		${LOCALBASE}/include/zstd.h ${LOCALBASE}/include/zstd_errors.h \
		${LOCALBASE}/include/pcre2.h ${LOCALBASE}/include/pcre2posix.h \
		${WRKDIR}/azbsd/include/
	@${LN} -sf ${LOCALBASE}/lib/libpcre2-8.so ${LOCALBASE}/lib/libpcre2-posix.so \
		${WRKDIR}/azbsd/lib/
	@${PRINTF} '%s\n' 'prefix=${WRKDIR}/azbsd' 'Name: libpcre2-8' \
		'Description: PCRE2 of devel/pcre2' \
		"Version: $$(pkgconf --modversion ${LOCALBASE}/libdata/pkgconfig/libpcre2-8.pc)" \
		'Libs: -L$${prefix}/lib -lpcre2-8' 'Cflags: -I$${prefix}/include' \
		> ${WRKDIR}/azbsd/pkgconfig/libpcre2-8.pc

post-configure:
	${REINPLACE_CMD} -Ee 's|(#define INCLUDE.*)"$$|\1 -I${PREFIX}/include"|' \
		-e 's|(#define LIBS .*)"$$|\1 -L${PREFIX}/lib"|' \
		${WRKSRC}/libmariadb/mariadb_config/mariadb_config.c
	${REINPLACE_CMD} 's|%%LOCALBASE%%|${PREFIX}|' \
		${WRKSRC}/scripts/mysql_config.sh

pre-install:
	${MKDIR} ${STAGEDIR}${ETCDIR}/conf.d

.if ${PKGNAMESUFFIX:M*-client}
post-install:
	${INSTALL_DATA} ${WRKDIR}/my.cnf.sample ${STAGEDIR}${ETCDIR}/my.cnf.sample
	${INSTALL_DATA} ${WRKDIR}/client.cnf.sample \
		${STAGEDIR}${ETCDIR}/conf.d/client.cnf.sample
	${RM} -r ${STAGEDIR}${DATADIR} \
		${STAGEDIR}${PREFIX}/include/mysql/server \
		${STAGEDIR}${ETCDIR}/init.d \
		${STAGEDIR}${PREFIX}/lib/mysql/pkgconfig
	@${SH} ${.CURDIR:H:H}/tools/hardening-check.sh ${STAGEDIR}${PREFIX}/bin ${STAGEDIR}${PREFIX}/lib/mysql

post-install-GSSAPI_NONE-off:
	${STRIP_CMD} ${STAGEDIR}${PREFIX}/lib/mysql/plugin/auth_gssapi_client.so

.else # ! ${PKGNAMESUFFIX:M*-client}
post-install:
	${INSTALL_DATA} ${WRKDIR}/server.cnf.sample \
		${STAGEDIR}${ETCDIR}/conf.d/server.cnf.sample
	${MV} ${STAGEDIR}${PREFIX}/share/user_map.conf \
		${STAGEDIR}${PREFIX}/etc/mysql/user_map.conf.sample
	${MV} ${STAGEDIR}${PREFIX}/share/pam_user_map.so \
		${STAGEDIR}${PREFIX}/lib/mysql/
	${RM} -r ${STAGEDIR}${PREFIX}/share/mysql/policy \
		${STAGEDIR}${PREFIX}/include/mysql/server/private \
		${STAGEDIR}${PREFIX}/lib/mysql/pkgconfig \
		${STAGEDIR}${PREFIX}/libexec/rcmysql \
		${STAGEDIR}/suite \
		${STAGEDIR}${ETCDIR}/init.d \
		${STAGEDIR}${ETCDIR}/logrotate.d \
		${STAGEDIR}${DOCSDIR}/COPYING
	${MKDIR} ${STAGEDIR}${MARIADB_LOGDIR}
	${SED} '/%%/d;/^@comment /d;s/^/@comment /' ${.CURDIR:H}/${PORTNAME}${PKGNAMESUFFIX:S/-server/-client/}/pkg-plist \
		>> ${TMPPLIST}
	@${SH} ${.CURDIR:H:H}/tools/hardening-check.sh ${STAGEDIR}${PREFIX}/bin ${STAGEDIR}${PREFIX}/libexec \
		${STAGEDIR}${PREFIX}/lib/mysql

post-install-MROONGA-on:
	${MV} ${STAGEDIR}${PREFIX}/share/groonga ${STAGEDIR}${DOCSDIR}/
	${RM}	${STAGEDIR}${DOCSDIR}/groonga/COPYING \
		${STAGEDIR}${DATADIR}/mroonga/COPYING

post-install-SPIDER-on:
	${MV} ${STAGEDIR}${ETCDIR}/conf.d/spider.cnf \
		${STAGEDIR}${ETCDIR}/conf.d/spider.cnf.sample

post-install-WSREP-on:
	${MV} ${STAGEDIR}${DATADIR}/wsrep.cnf \
		${STAGEDIR}${ETCDIR}/conf.d/wsrep.cnf.sample

.endif # ${PKGNAMESUFFIX:M*-client}

.include <bsd.port.mk>
