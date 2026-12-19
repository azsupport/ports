# net-mgmt/nagios-check_postgres of azsupport/ports in the place of the official one (its Makefile,
# distinfo, pkg-descr, pkg-plist and files/ at freebsd-ports f8c5246e, the pin of tools/build.sh):
# check_postgres 2.26.0, the latest release of upstream (the tags of github.com/bucardo/check_postgres,
# 17.12.2026), the Perl script that checks PostgreSQL for Nagios through psql; its link
# check_postgres_connection is a plugin of the Nagios of aZ, the official package until now (aZ,
# 12.12.2026 23:27: no official packages on his servers). The options of the official port: NAGIOS on
# (the 58 links libexec/nagios/check_postgres_<action>), CACTI off. Changes:
# - psql of databases/postgresql18-client of this tree (RUN_DEPENDS), in the place of USES=pgsql (the
#   LIB_DEPENDS of libpq of the official postgresql18-client, PGSQL_DEFAULT 18 of the pin): the script
#   links nothing, it runs psql. The client without OpenSSL, as the packages without -openssl in their
#   names take the chain without it (databases/postgresql18-server); one on postgresql18-client-openssl
#   would be a slave port of its own, nagios-check_postgres-openssl, for servers that want TLS (hostssl);
# - #!/usr/bin/env perl of upstream to ${LOCALBASE}/bin/perl (USES=shebangfix): the perl5 of this tree
#   whatever the PATH of the process that runs it. /etc/rc and service(8) give the daemons
#   PATH=/sbin:/bin:/usr/sbin:/usr/bin, without /usr/local/bin (libexec/rc/rc and
#   usr.sbin/service/service.sh of FreeBSD 15.1), and the fixin of ExtUtils::MakeMaker keeps
#   /usr/bin/env (it looks for env, not perl, in the PATH); psql by $PGBINDIR of the patch of the
#   official port, which made it in 2015 for psql not found when nrpe ran the script;
# - that patch written again at the lines of 2.26.0 (it applied with an offset of 3 lines);
# - AZBSD_CLANG=base: nothing to compile, no devel/llvm<N> among the dependencies of its build;
# - not the commits of upstream after 2.26.0, unreleased (commas in a --dbpass of one connection, a
#   variable not defined, the action lockwait).
# No ELF file (a Perl script and links to it): no measurement of the compilers, no line in their table.
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	check_postgres
PORTVERSION=	2.26.0
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	net-mgmt databases perl5
MASTER_SITES=	http://bucardo.org/downloads/
PKGNAMEPREFIX=	nagios-

MAINTAINER=	github@azsupport.com
COMMENT=	Monitor various attributes of your PostgreSQL database (of azsupport/ports)
WWW=		https://bucardo.org/check_postgres/

LICENSE=	BSD2CLAUSE

RUN_DEPENDS=	${LOCALBASE}/bin/psql:databases/postgresql18-client

AZBSD_CLANG=	base

NO_ARCH=	yes

USES=		perl5 shebangfix
USE_PERL5=	configure
SHEBANG_FILES=	check_postgres.pl

# This script is primarily used for monitoring via Nagios, but it also
# has output styles compatible with cacti or mrtg.  The options
# control whether symlinks get made to locations where those
# applications expect to find their plugin scripts.

OPTIONS_DEFINE=		NAGIOS CACTI
OPTIONS_DEFAULT=	NAGIOS
OPTIONS_SUB=		yes

NAGIOS_DESC=	Create symlinks in Nagios plugins dir
NAGIOS_PLUGINS=	${PREFIX}/libexec/nagios
NAGIOS_LINKS=	archive_ready		\
		autovac_freeze		\
		backends		\
		bloat			\
		checkpoint		\
		cluster_id		\
		commitratio		\
		connection		\
		custom_query		\
		database_size		\
		disabled_triggers	\
		disk_space		\
		fsm_pages		\
		fsm_relations		\
		hitratio		\
		hot_standby_delay	\
		index_size		\
		last_analyze		\
		last_autoanalyze	\
		last_autovacuum		\
		last_vacuum		\
		listener		\
		locks			\
		logfile			\
		new_version_bc		\
		new_version_box		\
		new_version_cp		\
		new_version_pg		\
		new_version_tnm		\
		partman_premake		\
		pgb_pool_cl_active	\
		pgb_pool_cl_waiting	\
		pgb_pool_maxwait	\
		pgb_pool_sv_active	\
		pgb_pool_sv_idle	\
		pgb_pool_sv_login	\
		pgb_pool_sv_tested	\
		pgb_pool_sv_used	\
		pgbouncer_backends	\
		pgbouncer_checksum	\
		pgbouncer_maxwait       \
		pgagent_jobs		\
		prepared_txns		\
		query_runtime		\
		query_time		\
		relation_size		\
		replicate_row		\
		same_schema		\
		sequence		\
		settings_checksum	\
		slony_status		\
		table_size		\
		timesync		\
		txn_idle		\
		txn_time		\
		txn_wraparound		\
		version			\
		wal_files

CACTI_DESC=	Create symlinks in Cacti scripts dir
CACTI_SCRIPTS=	${PREFIX}/share/cacti/scripts
CACTI_LINKS=	dbstats

.include <bsd.port.options.mk>

post-patch:
	${REINPLACE_CMD} -e s,%%LOCALBASE%%,${LOCALBASE}, ${WRKSRC}/check_postgres.pl

post-install-NAGIOS-on:
	@${MKDIR} ${STAGEDIR}${NAGIOS_PLUGINS}
.for l in ${NAGIOS_LINKS}
	${LN} -s ../../bin/check_postgres.pl \
		${STAGEDIR}${NAGIOS_PLUGINS}/check_postgres_${l}
.endfor

post-install-CACTI-on:
	@${MKDIR} ${STAGEDIR}${CACTI_SCRIPTS}
.for l in ${CACTI_LINKS}
	${LN} -s ../../../bin/check_postgres.pl \
		${STAGEDIR}${CACTI_SCRIPTS}/check_postgres_${l}
.endfor

regression-test: build
	@cd ${WRKSRC} && ${MAKE} test

.include <bsd.port.mk>
