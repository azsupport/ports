# textproc/elasticsearch68 of azsupport/ports: Elasticsearch 6.8.23, the last of 6.x
# (aZ, 11.11.2026: for the legacy sites, which run 6.8.16), back in the ports: the
# official port went on 2023-01-01, still at 6.8.16 (its last state, of the branch
# 2022Q4: the rc script with its profiles, the patch of elasticsearch.yml with the
# paths and xpack.ml.enabled: false, pkg-message, pkg-descr). 6.8.23 has log4j
# 2.17.1 (the fixes of Log4Shell and of its followers) and -Dlog4j2.formatMsgNoLookups.
# On OpenJDK 21 of this tree, java/openjdk21 (aZ, 12.11.2026: one JDK for
# Elasticsearch and OpenSearch; it was on OpenJDK 17 until then). Java 18 and
# later throw at System.setSecurityManager, which Elasticsearch 6 calls, unless
# the JVM has -Djava.security.manager=allow: jvm.options has it for 18 and later
# (as Elasticsearch 7.17 on those); JDK 24 and later have no Security Manager at
# all, so 21 is the last LTS it runs on. The four lines of the warning of the JDK
# about setSecurityManager and the two of JDK 21 about the COMPAT locale provider
# (which jvm.options keeps: the date formats of 6.x) are not on the terminal (aZ,
# 11.11.2026): the rc script puts what a start prints, bin/elasticsearch and the
# JVM until Elasticsearch has started and closes its stdout and stderr, into
# /var/log/elasticsearch/elasticsearch-console.log, written anew at each start,
# with no process beside the JVM for it. Until 03.12.2026 a bash and a grep took
# them out of its stderr through a named pipe of bash: the grep ended once
# Elasticsearch closed its stderr, but the bash stayed as a zombie of the JVM,
# which does not reap it (aZ, 03.12.2026, of the same filter of OpenSearch:
# «это же костыль»). The rc script runs it on
# OpenJDK 21 without elasticsearch_java_home in rc.conf: USES=java with
# JAVA_VERSION 21 gives it ${LOCALBASE}/openjdk21 (the official port had USE_JAVA,
# which the framework of today no longer knows; aZ had to set
# elasticsearch_java_home in rc.conf). Without the module
# x-pack-ml (its native programs are for Linux, macOS and Windows). JNA of
# devel/jna of this tree, as the official port: lib/jna.jar a link to its
# jna.jar, the bundled jna-5.5.0.jar out (aZ linked lib/jna.jar to it by hand
# after every install of the old package); devel/jna is ours (no X11 and JAWT,
# the libffi of azsupport), the one jna of a server for elasticsearch68 and
# opensearch both (aZ, 30.11.2026), and the launcher loads its native library
# from the file of that package, lib/jna/libjnidispatch.so (aZ, 12.11.2026:
# -Djna.boot.library.path and -Djna.nounpack, after the options of jvm.options
# and its -Djna.nosys=true, which they make of no matter: nothing unpacked or
# listed in ES_TMPDIR at a start; the jvm.options of an earlier package changes
# nothing). pkg takes any jna of that name for the dependency: the official
# jna, of the same name and version but without that file, satisfied it on a
# server where it was installed (aZ, 29.11.2026: a node of OpenSearch 2.17.1
# stopped at its bootstrap checks, without mlockall and the system call
# filter). So files/pkg-install stops the install of the package when the file
# is not there, a conflict with the command that puts our jna in the place of
# the other (aZ, 30.11.2026), and the rc script refuses a start without it. The
# paths of jvm.options in
# /var/log/elasticsearch, as the deb and rpm of Elastic have them: the fatal error
# files of the JVM (the tarball has them relative to lib/elasticsearch, which the
# user elasticsearch cannot write). No writes that are of no use (aZ, 11.11.2026):
# no heap dump at an OutOfMemoryError (a file as large as the heap), no GC log
# (the tarball: up to 32 files of 64 MB; the official port put it in ES_TMPDIR),
# nothing in /tmp: no /tmp/hsperfdata_elasticsearch (-XX:+PerfDisableSharedMem in
# jvm.options, -XX:-UsePerfData for the small JVMs of bin/elasticsearch and
# bin/elasticsearch-env and for the tools: elasticsearch-keystore,
# elasticsearch-plugin and the others run by hand leave none either, aZ,
# 12.11.2026), and the rc script sets ES_TMPDIR to the one
# /tmp/elasticsearch (elasticsearch_tmpdir of rc.conf), made anew at each start,
# where every run of a script made a new /tmp/elasticsearch-<number>
# (bin/elasticsearch-env has that directory as its default with no JVM to make
# one, and bin/elasticsearch started by hand makes it for its user); no
# archives of old logs: the log files of the tarball stay as they are, each rolled
# at its size alone and the rolled file deleted at once
# (files/log4j2-rollover.properties; the tarball: every day, compressed, kept).
# jvm.options for OpenJDK 17 and later (aZ, 11.11.2026; files/patch-config_jvm.options, each
# change with its source in a comment of the file): -XX:UseAVX=2 for JDK 10 alone
# (Elastic dropped it in 7.1: fixed in JDK 11; on JDK 17 it warned at every start
# on a CPU without AVX2), -XX:+ExitOnOutOfMemoryError (7.16), -XX:ReplayDataFile
# (8.x); the G1 options of 6.8.23 for JDK 14 and later stay. The heap of a server:
# -Xms and -Xmx in ES_JAVA_OPTS, after jvm.options, so that jvm.options is one
# file for all (its 31g, below the cutoff of compressed oops near 32 GB, only
# for bin/elasticsearch started by hand; aZ, 12.11.2026; the tarball: 1g):
# elasticsearch_heap of rc.conf when it is set, else the rc script chooses it,
# as those of textproc/opensearch217 and opensearch219 (aZ, 30.11.2026 10:51:
# «ставим везде 31 кроме тех где node.data: false node.ingest: false ... там
# ставим 4 или 6, сам реши»; 11:11, to the question whether Elasticsearch 6 too:
# «да»): 31g, and 6g on a node that holds no data and runs no ingest (node.data:
# false and node.ingest: false); at most half of the RAM, shared by the profiles
# that are enabled; with bootstrap.memory_lock: true a start says when the
# memory would not be locked, with the sysctl that would lock it; "service
# elasticsearch heap" shows the heap, why, and the lock.
# Three classes of the server built again with our changes (aZ, 27.11.2026 00:39,
# on the crash of a node by one search request, the review of 12.11.2026): their
# sources of the tag v6.8.23 of elastic/elasticsearch (files/src, Apache License
# 2.0, the code outside x-pack) with files/patch-azsupport-src_*, compiled for Java 8
# (--release 8, as the jar of the tarball) by the javac of the OpenJDK 21 of USES=java
# against lib/*.jar, and put into lib/elasticsearch-${PORTVERSION}.jar in the place of
# those of Elastic: Regex.simpleMatch without recursion (a field name of query_string
# with 5000 escaped \* took it past the end of the stack, the node exited:
# CVE-2023-31419, CVE-2026-72636), and a query_string or simple_query_string nested
# too deeply (3000 and 15000 brackets) a request error, 400, where the
# StackOverflowError of the parser of Lucene ended the node. Our own code: what
# Elastic did in 7.17, 8.x and 9.x is not under the Apache License 2.0.
# The port and its package were textproc/elasticsearch6 and elasticsearch6 until
# 07.12.2026, named now after the line of Elasticsearch they follow, 6.8, as
# textproc/kibana68 (aZ, 07.12.2026 19:06: «у нас же ещё kibana6 с таким названием не
# полным и elasticsearch6, их тоже в переименование»): PKGNAMESUFFIX alone, so the
# service elasticsearch, its user and group, the paths of its configuration, data,
# logs and pid are those of before (MOVED; a server renames its package in the
# database of pkg: README.md, "A server with elasticsearch6 or kibana6").
# The configuration is root's, read by the group of Elasticsearch (aZ,
# 08.12.2026 15:41: «почему бы не делать рута владельцем, а группой юзера
# программы давать только чтение?», as textproc/manticore): ETCDIR
# root:elasticsearch 0750 (elasticsearch:elasticsearch 0755 until then), the
# samples, and so the configuration pkg makes of them, root:elasticsearch 0640
# (root:wheel until then). Elasticsearch 6.8 made its keystore in ETCDIR itself
# at its first start, and writes it again when its format is old (Bootstrap and
# KeyStoreWrapper of 6.8.23: a new file in the directory, moved over the
# keystore), which it cannot do in a directory of root: the rc script makes it
# and upgrades it as root before each start (elasticsearch-keystore create and
# upgrade), root:elasticsearch 0640. pkg changes neither a configuration
# installed before nor its directory: the rc script warns when the user of
# Elasticsearch can change any of it, with the commands that make it root's,
# and pkg-message has them.
# Copyright (c) aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	elasticsearch
PORTVERSION=	6.8.23
PORTREVISION=	${AZSUPPORT_STAMP:U0}
CATEGORIES=	textproc java devel
MASTER_SITES=	https://artifacts.elastic.co/downloads/${PORTNAME}/
PKGNAMESUFFIX=	68

MAINTAINER=	github@azsupport.com
COMMENT=	Full-text search engine for Java (of azsupport/ports)
WWW=		https://www.elastic.co/ \
		https://github.com/azsupport/ports

# The licenses of what this package has (aZ, 12.11.2026: X-Pack stays, for the
# monitoring that Kibana shows; the official port named Apache 2.0 alone). The
# tarball is the default distribution: its LICENSE.txt is the Elastic License
# agreement (1.0, that of 6.x), under which the binaries of the default
# distribution are ("The build produces two sets of binaries - one set that
# falls under the Elastic License and another set that falls under Apache
# License 2.0. The binaries that contain `-oss` in the artifact name are
# licensed under Apache License 2.0": LICENSE.txt of elastic/elasticsearch at
# v6.8.23; distribution/archives/build.gradle puts licenses/ELASTIC-LICENSE.txt
# into the tarball as LICENSE.txt); the code outside x-pack is under Apache 2.0
# (the same file; NOTICE.txt of the tarball: Elasticsearch and the notices of
# what it bundles). post-patch checks which file is which.
# What the Elastic License 1.0 allows (its text, the LICENSE.txt of the tarball):
# the use of the Basic features at no charge (1.1), for the internal business
# operations of the licensee and of its contractors and affiliates (6.5); not to
# "transfer, sell, rent, lease, distribute, sublicense [...] Elastic Software
# Object Code, in whole or in part, to any third party" (1.2 iii), nor to
# "modify, copy or use" it otherwise (1.2 ii); for a distribution, commercial or
# not, Elastic's permission (1.2, its end). So none of the permissions of the
# ports for it: no mirror and no sale of the distfile or of the package, and no
# acceptance for the user (it is an agreement that the use accepts).
LICENSE=	APACHE20 ELASTIC10
LICENSE_COMB=	multi
LICENSE_NAME_ELASTIC10=	Elastic License 1.0 (the default distribution: X-Pack)
LICENSE_FILE_ELASTIC10=	${WRKSRC}/LICENSE.txt
LICENSE_PERMS_ELASTIC10=	none

# JNA of devel/jna by the file of its native library, which the launcher
# loads: so the ports check it when they build; pkg takes any jna of the name
# for it at an install (files/pkg-install checks the file)
RUN_DEPENDS=	bash>0:shells/bash \
		${LOCALBASE}/lib/jna/libjnidispatch.so:devel/jna

USES=		cpe java shebangfix
CPE_VENDOR=	elastic

CONFLICTS_INSTALL=	elasticsearch elasticsearch[0-9] elasticsearch[0-9][0-9]

NO_ARCH=	yes
JAVA_VERSION=	21
# the sources of files/src built again (do-build), under ${WRKSRC}/azsupport-src
ES_AZSUPPORT_SRC=	org/elasticsearch/common/regex/Regex.java \
			org/elasticsearch/index/query/QueryStringQueryBuilder.java \
			org/elasticsearch/index/query/SimpleQueryStringBuilder.java
USE_RC_SUBR=	${PORTNAME}
SHEBANG_FILES=	bin/elasticsearch \
		bin/elasticsearch-certgen \
		bin/elasticsearch-certutil \
		bin/elasticsearch-cli \
		bin/elasticsearch-croneval \
		bin/elasticsearch-env \
		bin/elasticsearch-keystore \
		bin/elasticsearch-migrate \
		bin/elasticsearch-plugin \
		bin/elasticsearch-saml-metadata \
		bin/elasticsearch-setup-passwords \
		bin/elasticsearch-shard \
		bin/elasticsearch-sql-cli \
		bin/elasticsearch-syskeygen \
		bin/elasticsearch-translog \
		bin/elasticsearch-users \
		bin/x-pack-env \
		bin/x-pack-security-env \
		bin/x-pack-watcher-env

OPTIONS_DEFINE=	DOCS

.include <bsd.port.options.mk>

CONFIG_FILES=	elasticsearch.yml \
		jvm.options \
		log4j2.properties \
		role_mapping.yml \
		roles.yml
BINS=		elasticsearch \
		elasticsearch-certgen \
		elasticsearch-certutil \
		elasticsearch-cli \
		elasticsearch-croneval \
		elasticsearch-env \
		elasticsearch-keystore \
		elasticsearch-migrate \
		elasticsearch-plugin \
		elasticsearch-saml-metadata \
		elasticsearch-setup-passwords \
		elasticsearch-shard \
		elasticsearch-sql-cli \
		elasticsearch-sql-cli-${PORTVERSION}.jar \
		elasticsearch-syskeygen \
		elasticsearch-translog \
		elasticsearch-users \
		x-pack-env \
		x-pack-security-env \
		x-pack-watcher-env

PORTDOCS=	LICENSE.txt \
		NOTICE.txt \
		README.textile

# the appenders and loggers of the config/log4j2.properties of the tarball (post-patch)
ES_LOG4J=	appender.audit_rolling appender.console appender.deprecated_audit_rolling \
		appender.deprecation_rolling appender.index_indexing_slowlog_rolling \
		appender.index_search_slowlog_rolling appender.rolling logger.action \
		logger.deprecation logger.index_indexing_slowlog \
		logger.index_search_slowlog_rolling logger.saml2_decrypt \
		logger.samlxml_decrypt logger.xmlsig \
		logger.xpack_security_audit_deprecated_logfile \
		logger.xpack_security_audit_logfile

SEARCHUSER?=	elasticsearch
SEARCHGROUP?=	${SEARCHUSER}
USERS=		${SEARCHUSER}
GROUPS=		${SEARCHGROUP}

SUB_LIST=	ETCDIR=${ETCDIR} JAVA_HOME=${JAVA_HOME}
# pkg-message: a message for an upgrade from a package on OpenJDK 17 too (what to
# do with elasticsearch_java_home of rc.conf and with openjdk17): its
# maximum_version is 6.8.23_26111400, 14.11.2026 00:00 UTC (PORTREVISION is the
# hour of the build, yymmddhh in UTC), as every package on 17 was built before
# (the official 6.8.16 too)
SUB_FILES=	pkg-install pkg-message

post-extract:
	# the sources of the classes built again, where files/patch-azsupport-src_* patch them
	@${MKDIR} ${WRKSRC}/azsupport-src
	@(cd ${FILESDIR}/src && ${COPYTREE_SHARE} . ${WRKSRC}/azsupport-src)

post-patch:
	# the license files of the tarball: LICENSE.txt the Elastic License agreement,
	# NOTICE.txt that of Elasticsearch (LICENSE_FILE_ELASTIC10, PORTDOCS)
	@[ "$$(${HEAD} -n 1 ${WRKSRC}/LICENSE.txt)" = "ELASTIC LICENSE AGREEMENT" ] && \
		${GREP} -q '^  1\.1 Object Code End User License\.' ${WRKSRC}/LICENSE.txt && \
		${GREP} -q 'distribute, sublicense, loan or otherwise transfer, Elastic Software Object' ${WRKSRC}/LICENSE.txt && \
		[ "$$(${HEAD} -n 1 ${WRKSRC}/NOTICE.txt)" = "Elasticsearch" ] && \
		${GREP} -q 'The Apache Software' ${WRKSRC}/NOTICE.txt || \
		{ ${ECHO_MSG} "LICENSE.txt, NOTICE.txt of the tarball: not the Elastic License 1.0 and the notice of Elasticsearch: $$(${HEAD} -n 1 ${WRKSRC}/LICENSE.txt), $$(${HEAD} -n 1 ${WRKSRC}/NOTICE.txt)"; ${FALSE}; }
	# ML is not supported on FreeBSD
	@${RM} -r ${WRKSRC}/modules/x-pack-ml
	# the JNA of devel/jna instead (do-install)
	@${RM} ${WRKSRC}/lib/jna-*.jar
	# and its native library loaded by the launcher from the file of devel/jna,
	# that of the RUN_DEPENDS above (files/patch-bin_elasticsearch: after the
	# options of jvm.options)
	@${REINPLACE_CMD} -e 's|%%LOCALBASE%%|${LOCALBASE}|g' ${WRKSRC}/bin/elasticsearch
	@[ "$$(${GREP} -c -F -x -e '    -Djna.boot.library.path=${LOCALBASE}/lib/jna \' \
		-e '    -Djna.nounpack=true \' ${WRKSRC}/bin/elasticsearch)" = 4 ] || \
		{ ${ECHO_MSG} "bin/elasticsearch: not the JNA of devel/jna in its two starts: $$(${GREP} -n 'jna' ${WRKSRC}/bin/elasticsearch | ${TR} '\n' ' ')"; ${FALSE}; }
	# of JNA in config/jvm.options only the -Djna.nosys=true of the tarball
	@[ "$$(${GREP} -v '^#' ${WRKSRC}/config/jvm.options | ${GREP} -i -e 'jna' -e '%%')" = "-Djna.nosys=true" ] || \
		{ ${ECHO_MSG} "config/jvm.options: not the JNA of the tarball alone: $$(${GREP} -v '^#' ${WRKSRC}/config/jvm.options | ${GREP} -i -e 'jna' -e '%%' | ${TR} '\n' ' ')"; ${FALSE}; }
	# files/patch-config_jvm.options: the paths, and what it sets for OpenJDK 17 and later
	@! ${GREP} -q '^[0-9:-]*-XX:[+]*HeapDump' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^-XX:ErrorFile=/var/log/elasticsearch/hs_err_pid%p\.log$$' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^-XX:ReplayDataFile=/var/log/elasticsearch/replay_pid%p\.log$$' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^-XX:+PerfDisableSharedMem$$' ${WRKSRC}/config/jvm.options && \
		! ${GREP} -E -q '^[0-9:-]*-(Xlog|XX:[^ ]*GC(Log|Details|DateStamps|ApplicationStoppedTime)|XX:+PrintTenuringDistribution)' ${WRKSRC}/config/jvm.options && \
		! ${GREP} -v '^#' ${WRKSRC}/config/jvm.options | ${GREP} -E -q '(=|:)(logs/|data$$)' || \
		{ ${ECHO_MSG} "config/jvm.options: the paths are not those of files/patch-config_jvm.options"; ${FALSE}; }
	@${GREP} -q '^10:-XX:UseAVX=2$$' ${WRKSRC}/config/jvm.options && \
		! ${GREP} -q '^10-:' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^9-:-XX:+ExitOnOutOfMemoryError$$' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^14-:-XX:G1ReservePercent=25$$' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^-Dlog4j2\.formatMsgNoLookups=true$$' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^-Xms31g$$' ${WRKSRC}/config/jvm.options && ${GREP} -q '^-Xmx31g$$' ${WRKSRC}/config/jvm.options || \
		{ ${ECHO_MSG} "config/jvm.options: not the options of files/patch-config_jvm.options"; ${FALSE}; }
	@! ${GREP} -q -e '>(' -e '^export TMPDIR=' ${WRKSRC}/bin/elasticsearch && \
		${GREP} -q '^18-:-Djava\.security\.manager=allow$$' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^9-:-Djava\.locale\.providers=COMPAT$$' ${WRKSRC}/config/jvm.options && \
		! ${GREP} -q 'BiasedLocking' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^  if ! mkdir -m 0700 "\$$ES_TMPDIR"; then$$' ${WRKSRC}/bin/elasticsearch
	# No JVM of the scripts leaves /tmp/hsperfdata_<user>: -XX:-UsePerfData for the
	# small ones (the check of the Java version of bin/elasticsearch-env, the parser of
	# jvm.options of bin/elasticsearch), for the tools (the ES_JAVA_OPTS of
	# bin/elasticsearch-cli, which every tool but the next runs) and for
	# bin/elasticsearch-sql-cli (java -jar); the server has -XX:+PerfDisableSharedMem
	# in jvm.options. And no /tmp/elasticsearch-<number> of every run of a script:
	# without ES_TMPDIR bin/elasticsearch-env started a JVM (TempDirectory) that
	# made one; ES_TMPDIR is now the /tmp/elasticsearch of the rc script, which
	# bin/elasticsearch alone uses and makes (files/patch-bin_elasticsearch): the
	# tools do not pass it to their JVM, whose java.io.tmpdir stays /tmp (the
	# copy of the zip of elasticsearch-plugin install, which it removes itself at
	# its end: InstallPluginCommand.close; tools/elastic-test.sh installs one).
	@${REINPLACE_CMD} -e 's|"\$$JAVA" -cp "\$$ES_CLASSPATH" org\.elasticsearch\.tools\.|"$$JAVA" -XX:-UsePerfData -cp "$$ES_CLASSPATH" org.elasticsearch.tools.|' \
		-e 's|^  ES_TMPDIR=`"\$$JAVA" .*\.TempDirectory`$$|  ES_TMPDIR=/tmp/elasticsearch|' \
		-e 's|^ES_JAVA_OPTS="-Xms4m -Xmx64m -XX:+UseSerialGC \$${ES_JAVA_OPTS}"$$|ES_JAVA_OPTS="-Xms4m -Xmx64m -XX:+UseSerialGC -XX:-UsePerfData $${ES_JAVA_OPTS}"|' \
		-e 's|^  -jar "\$$CLI_JAR" \\$$|  -XX:-UsePerfData -jar "$$CLI_JAR" \\|' \
		${WRKSRC}/bin/elasticsearch ${WRKSRC}/bin/elasticsearch-env \
		${WRKSRC}/bin/elasticsearch-cli ${WRKSRC}/bin/elasticsearch-sql-cli
	@cd ${WRKSRC}/bin && \
		[ "$$(${GREP} -l '"\$$JAVA"' ${BINS:N*.jar} | ${TR} '\n' ' ')" = "elasticsearch elasticsearch-cli elasticsearch-env elasticsearch-sql-cli " ] && \
		! ${GREP} -h '"\$$JAVA"' ${BINS:N*.jar} | ${GREP} -q -v -E '^(if \[ ! -x "\$$JAVA" \]; then|[A-Z_]*=`"\$$JAVA" -XX:-UsePerfData -cp .*`|"\$$JAVA" -XX:-UsePerfData -cp .*| *"\$$JAVA" \\)$$' && \
		[ "$$(${GREP} -c '"\$$JAVA" -XX:-UsePerfData -cp "\$$ES_CLASSPATH" org\.elasticsearch\.tools\.' elasticsearch)" = 1 ] && \
		[ "$$(${GREP} -c '"\$$JAVA" -XX:-UsePerfData -cp "\$$ES_CLASSPATH" org\.elasticsearch\.tools\.' elasticsearch-env)" = 1 ] && \
		[ "$$(${GREP} -c '^ *"\$$JAVA" \\$$' elasticsearch)" = 2 ] && \
		[ "$$(${GREP} -c '^ *"\$$JAVA" \\$$' elasticsearch-cli)" = 1 ] && \
		[ "$$(${GREP} -c '^ *"\$$JAVA" \\$$' elasticsearch-sql-cli)" = 1 ] && \
		${GREP} -q '^ES_JAVA_OPTS="-Xms4m -Xmx64m -XX:+UseSerialGC -XX:-UsePerfData \$${ES_JAVA_OPTS}"$$' elasticsearch-cli && \
		${GREP} -q '^  -XX:-UsePerfData -jar "\$$CLI_JAR" \\$$' elasticsearch-sql-cli && \
		${GREP} -q '^  ES_TMPDIR=/tmp/elasticsearch$$' elasticsearch-env && \
		! ${GREP} -q 'TempDirectory' ${BINS:N*.jar} || \
		{ ${ECHO_MSG} "bin: not the JVMs this port gives -XX:-UsePerfData (the two small ones, elasticsearch-cli, elasticsearch-sql-cli; the two of the server by jvm.options), or the TempDirectory of bin/elasticsearch-env is not replaced"; ${FALSE}; }
	# config/log4j2.properties: that of the tarball, which has to be the one this was
	# written for (its appenders and loggers), with files/log4j2-rollover.properties
	# in place of its lines of rollover
	@[ "$$(${SED} -n -E 's/^(appender|logger)\.([a-z0-9_]+)\.name *=.*/\1.\2/p' ${WRKSRC}/config/log4j2.properties | ${SORT} | ${TR} '\n' ' ')" = "${ES_LOG4J:O} " ] || \
		{ ${ECHO_MSG} "config/log4j2.properties of the tarball: its appenders and loggers are not those files/log4j2-rollover.properties was written for: $$(${SED} -n -E 's/^(appender|logger)\.([a-z0-9_]+)\.name *=.*/\1.\2/p' ${WRKSRC}/config/log4j2.properties | ${SORT} | ${TR} '\n' ' ')"; ${FALSE}; }
	@${REINPLACE_CMD} -E -e '/^appender\.[a-z0-9_]+\.(filePattern|policies|strategy)[. ]/d' ${WRKSRC}/config/log4j2.properties
	@${CAT} ${FILESDIR}/log4j2-rollover.properties >> ${WRKSRC}/config/log4j2.properties
	@[ "$$(${GREP} -c '^appender\.[a-z0-9_]*\.filePattern = .*\.log\.%i\.rolled$$' ${WRKSRC}/config/log4j2.properties)" = 6 ] && \
		[ "$$(${GREP} -c '^appender\.[a-z0-9_]*\.filePattern' ${WRKSRC}/config/log4j2.properties)" = 6 ] && \
		[ "$$(${GREP} -c '^appender\.[a-z0-9_]*\.strategy\.action\.type = Delete$$' ${WRKSRC}/config/log4j2.properties)" = 6 ] && \
		! ${GREP} -v '^#' ${WRKSRC}/config/log4j2.properties | ${GREP} -E -q 'TimeBasedTriggeringPolicy|\.gz|%d\{yyyy|IfAccumulatedFileSize' && \
		${GREP} -q '^rootLogger\.level = info$$' ${WRKSRC}/config/log4j2.properties || \
		{ ${ECHO_MSG} "config/log4j2.properties: not the rollover of files/log4j2-rollover.properties alone"; ${FALSE}; }

do-build:
	# the classes of files/src with our changes, for Java 8 as those of the tarball
	@${RM} -r ${WRKDIR}/azsupport-classes
	@${MKDIR} ${WRKDIR}/azsupport-classes
	${JAVAC} --release 8 -Xlint:-options -encoding UTF-8 -cp "${WRKSRC}/lib/*" \
		-d ${WRKDIR}/azsupport-classes ${ES_AZSUPPORT_SRC:S|^|${WRKSRC}/azsupport-src/|}
	cd ${WRKDIR}/azsupport-classes && ${JAR} uf ${WRKSRC}/lib/elasticsearch-${PORTVERSION}.jar org
	# each class built is in the jar as it was built, and of Java 8 (major 52); the
	# jar has each of the classes of the three sources
	@cd ${WRKDIR}/azsupport-classes && for c in $$(${FIND} org -name '*.class'); do \
		unzip -p ${WRKSRC}/lib/elasticsearch-${PORTVERSION}.jar "$$c" | cmp -s - "$$c" && \
		[ "$$(od -An -j6 -N2 -tx1 "$$c" | ${TR} -d ' \n')" = 0034 ] || \
		{ ${ECHO_MSG} "lib/elasticsearch-${PORTVERSION}.jar: $$c is not the class built here, or not of Java 8"; exit 1; }; \
		done
	@for s in ${ES_AZSUPPORT_SRC}; do \
		[ -f "${WRKDIR}/azsupport-classes/$${s%.java}.class" ] || \
		{ ${ECHO_MSG} "no class of $$s"; exit 1; }; \
		done
	@${GREP} -q 'azsupport/ports: a loop instead of the recursion' ${WRKSRC}/azsupport-src/org/elasticsearch/common/regex/Regex.java && \
		[ "$$(${GREP} -c 'catch (StackOverflowError e)' ${WRKSRC}/azsupport-src/org/elasticsearch/index/query/QueryStringQueryBuilder.java ${WRKSRC}/azsupport-src/org/elasticsearch/index/query/SimpleQueryStringBuilder.java | ${SED} 's/.*://' | ${TR} '\n' ' ')" = "1 1 " ] || \
		{ ${ECHO_MSG} "azsupport-src: not the sources of files/patch-azsupport-src_*"; exit 1; }

do-install:
	${MKDIR} ${STAGEDIR}${PREFIX}/etc/elasticsearch
.for f in ${CONFIG_FILES}
	${INSTALL} ${WRKSRC}/config/${f} ${STAGEDIR}${ETCDIR}/${f}.sample
.endfor
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/elasticsearch/bin
.for f in ${BINS}
	${INSTALL_SCRIPT} ${WRKSRC}/bin/${f} ${STAGEDIR}${PREFIX}/lib/elasticsearch/bin
.endfor
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/elasticsearch/lib
	(cd ${WRKSRC}/lib && ${COPYTREE_SHARE} . ${STAGEDIR}${PREFIX}/lib/elasticsearch/lib/ "-name *\.jar")

	${MKDIR} ${STAGEDIR}${PREFIX}/lib/elasticsearch/modules
	(cd ${WRKSRC}/modules && ${COPYTREE_SHARE} . ${STAGEDIR}${PREFIX}/lib/elasticsearch/modules/)
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/elasticsearch/plugins
	${MKDIR} ${STAGEDIR}${PREFIX}/libexec/elasticsearch
	${INSTALL} -lrs ${STAGEDIR}${ETCDIR} ${STAGEDIR}${PREFIX}/lib/elasticsearch/config
	${LN} -sf ${JAVAJARDIR}/jna.jar ${STAGEDIR}${PREFIX}/lib/elasticsearch/lib/jna.jar

do-install-DOCS-on:
	${MKDIR} ${STAGEDIR}${DOCSDIR}
.for f in ${PORTDOCS}
	${INSTALL_DATA} ${WRKSRC}/${f} ${STAGEDIR}${DOCSDIR}
.endfor

post-install:
	# JNA: a link to the jna.jar of devel/jna, no other JNA; the rc script on the
	# OpenJDK 21 of the dependency (its file of the work directory: install-rc-script
	# puts it into the stage directory after post-install)
	@[ "$$(readlink ${STAGEDIR}${PREFIX}/lib/elasticsearch/lib/jna.jar)" = "${JAVAJARDIR}/jna.jar" ] && \
		! ls ${STAGEDIR}${PREFIX}/lib/elasticsearch/lib/jna-*.jar > /dev/null 2>&1 || \
		{ ${ECHO_MSG} "lib/jna.jar is not the link to ${JAVAJARDIR}/jna.jar alone"; ${FALSE}; }
	@[ "${JAVA_HOME}" = "${LOCALBASE}/openjdk21" ] && \
		${GREP} -q 'elasticsearch_java_home="${LOCALBASE}/openjdk21"' ${WRKDIR}/elasticsearch || \
		{ ${ECHO_MSG} "rc.d/elasticsearch: elasticsearch_java_home is not ${LOCALBASE}/openjdk21 (JAVA_HOME ${JAVA_HOME})"; ${FALSE}; }
	@${GREP} -q '^export ES_JAVA_OPTS="-Xms$${_heap} -Xmx$${_heap}"$$' ${WRKDIR}/elasticsearch && \
		${GREP} -q '_facts="$$(elasticsearch_memory_facts "$${elasticsearch_config}/elasticsearch.yml")"' ${WRKDIR}/elasticsearch && \
		${GREP} -q '^    _heap="$${elasticsearch_heap}"$$' ${WRKDIR}/elasticsearch && \
		${GREP} -q '^export ES_TMPDIR="$${elasticsearch_tmpdir}"$$' ${WRKDIR}/elasticsearch && \
		${GREP} -q -x '    elasticsearch_owners' ${WRKDIR}/elasticsearch && \
		${GREP} -q -x '    elasticsearch_keystore' ${WRKDIR}/elasticsearch && \
		${GREP} -q -F 'ES_JAVA_OPTS= ${PREFIX}/lib/elasticsearch/bin/elasticsearch-keystore $${_c}' ${WRKDIR}/elasticsearch && \
		[ "$$(${GREP} -c '^[[:space:]]*command_args="-d --pidfile=\$${pidfile} > \$${_consolelog} 2>&1"$$' ${WRKDIR}/elasticsearch)" = 2 ] && \
		${SH} -n ${WRKDIR}/elasticsearch || \
		{ ${ECHO_MSG} "rc.d/elasticsearch: no heap of elasticsearch_heap or of the roles of the node, no ES_TMPDIR, no warning on the owners of the configuration or no keystore of root, no console log of a start (with profiles too), or not a script of sh"; ${FALSE}; }
.for f in ${CONFIG_FILES}
	${ECHO} "@sample(root,${SEARCHGROUP},640) ${ETCDIR}/${f}.sample" >> ${TMPPLIST}
.endfor
	${FIND} -s ${STAGEDIR}${PREFIX}/lib/elasticsearch -not -type d | ${SORT} | \
		${SED} -e 's#^${STAGEDIR}${PREFIX}/##' >> ${TMPPLIST}
	${ECHO} "@dir lib/elasticsearch/plugins" >> ${TMPPLIST}
	${ECHO} "@dir libexec/elasticsearch" >> ${TMPPLIST}
	${ECHO} "@dir(root,${SEARCHGROUP},0750) ${ETCDIR}" >> ${TMPPLIST}

.include <bsd.port.mk>
