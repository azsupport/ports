# textproc/opensearch211 of azsupport/ports: OpenSearch 2.11.1, the last of 2.11.x
# (aZ, 01.12.2026: for a node of a cluster that runs 2.11.1, until that cluster
# moves to 2.17 or 2.19), named as the official versioned ports. It is
# textproc/opensearch217 of this tree on the bundle of 2.11.1 (aZ, 01.12.2026:
# by its pattern): its rc script, jvm.options, rollover of the logs, JNA of
# devel/jna, the heap of the rc script and the checks below are those of that
# port, whose head says why; its patches apply to the files of 2.11.1.
#
# On OpenJDK 21, java/openjdk21 of ours (headless; aZ, 01.12.2026), not the JDK
# of the bundle (Temurin 17.0.8). OpenSearch names Java 11 and 17 for 2.11.x and
# 21 from 2.12.0, so 2.11.1 on 21 was tried first, in a jail of a build server
# on 01.12.2026: the bundle on java/openjdk21 21.0.13.1 of this tree started,
# loaded the plugins below, indexed and found a document, and made a snapshot
# to a repository of type fs and restored it, with no [ERROR] in its log; the
# package is tried the same way, through its rc script, before it is published.
# If 21 does not hold, java/openjdk17 comes back for this port alone (aZ,
# 01.12.2026). The jvm.options of 2.11.1 adds the module jdk.incubator.vector for
# JDK 20 alone (20:, where 2.17.1 has 20-:): a JVM of 21 runs without it.
#
# The plugins (aZ, 01.12.2026): those of the bundle without the two that
# textproc/opensearch217 leaves out, for the same reasons; the final list after
# a check of the nodes of that cluster:
#   out: opensearch-security, opensearch-performance-analyzer;
#   in:  opensearch-knn without its native libraries (KNN_NATIVE_LIBS below)
#        and opensearch-neural-search, since 08.12.2026 as in
#        textproc/opensearch217, opensearch-alerting, opensearch-anomaly-detection,
#        opensearch-asynchronous-search, opensearch-cross-cluster-replication,
#        opensearch-custom-codecs, opensearch-geospatial,
#        opensearch-index-management, opensearch-job-scheduler, opensearch-ml
#        (without the native code of its local models, as in
#        textproc/opensearch217: onnxruntime_gpu-1.14.0.jar, ONNX Runtime with
#        CUDA, 278 MiB, and tokenizers-0.21.0.jar, the tokenizers of DJL,
#        20 MiB; no netty of its own in 2.11.1), opensearch-notifications,
#        opensearch-notifications-core, opensearch-observability,
#        opensearch-reports-scheduler, opensearch-security-analytics,
#        opensearch-sql; the modules of the server all.
# Otherwise 2.11.1 against 2.17.1: netty 4.1.100.Final; config/log4j2.properties
# without the search request slowlog (10 files rolled, 12 in 2.17.1);
# bin/opensearch reads the password of the keystore from its console alone
# (2.17.1 also from KEYSTORE_PASSWORD). No jar of the bundle is replaced.
#
# What a start prints goes into the console log of the rc script,
# /var/log/opensearch/opensearch-console.log, as for textproc/opensearch217
# (whose head says why); 2.11.1 on JDK 21 prints the warnings of
# System::setSecurityManager and of the COMPAT locale provider there (no
# jdk.incubator.vector: its line of jvm.options is for JDK 20 alone).
# The configuration is root's, read by the group of OpenSearch (aZ, 08.12.2026
# 15:41: «почему бы не делать рута владельцем, а группой юзера программы давать
# только чтение?», as textproc/manticore; opensearch:opensearch until then):
# ETCDIR and the directories of the configuration of the plugins root:opensearch
# 0750, the samples, and so the configuration pkg makes of them, root:opensearch
# 0640. OpenSearch made its keystore in ETCDIR itself at its first start, and
# writes it again when its format is old (Bootstrap and KeyStoreWrapper of
# 2.x: a new file in the directory, moved over the keystore), which it cannot
# do in a directory of root: the rc script makes it and upgrades it as root
# before each start (opensearch-keystore create and upgrade), root:opensearch
# 0640. pkg changes neither a configuration installed before nor its directory
# (pkg 2.9.0 and later keep the owners of a directory that is there): the rc
# script warns when the user of OpenSearch can change any of it, with the
# commands that make it root's, and pkg-message has them.
# A new ETCDIR is made by files/pkg-install before the extraction, root:opensearch
# 0750 (the check of 08.12.2026, build-jail.yml 48130713140: on a system without
# OpenSearch the directories of the plugins were root:wheel 0755): pkg (2.9.2 of
# the builds, 2.9.4, and its main of 11.12.2026) extracts a directory that is not
# there into a temporary one, makes the directories in it as it writes their
# files, which pkg create puts before the directories, and keeps the owner and
# mode of a directory it then finds there (create_dir of libpkg/pkg_add.c); in an
# ETCDIR that is there the directory of each plugin is a new one, and gets the
# owner and mode of the plist.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	opensearch
DISTVERSION=	2.11.1
DISTVERSIONSUFFIX=	-linux-x64
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	textproc java devel
MASTER_SITES=	https://artifacts.opensearch.org/releases/bundle/${PORTNAME}/${DISTVERSION}/
PKGNAMESUFFIX=	211

MAINTAINER=	github@azsupport.com
COMMENT=	Full-text search engine for Java (of azsupport/ports)
WWW=		https://opensearch.org/ \
		https://github.com/azsupport/ports

LICENSE=	APACHE20

# JNA of devel/jna by the file of its native library, which the launcher
# loads: so the ports check it when they build; pkg takes any jna of the name
# for it at an install (files/pkg-install checks the file)
RUN_DEPENDS=	bash>0:shells/bash \
		${LOCALBASE}/lib/jna/libjnidispatch.so:devel/jna

USES=		cpe java shebangfix

CONFLICTS_INSTALL=	opensearch opensearch[0-9][0-9] opensearch[0-9][0-9][0-9]

NO_ARCH=	yes
NO_BUILD=	yes
JAVA_VERSION=	21
USE_RC_SUBR=	${PORTNAME}
SHEBANG_FILES=	bin/opensearch bin/opensearch-cli \
		bin/opensearch-env bin/opensearch-env-from-file \
		bin/opensearch-keystore bin/opensearch-node \
		bin/opensearch-plugin bin/opensearch-shard

WRKSRC=		${WRKDIR}/${PORTNAME}-${PORTVERSION}

CONFIG_FILES=	opensearch.yml jvm.options log4j2.properties
PLUGINS_CONFIG_FILES= \
		opensearch-notifications-core/notifications-core.yml \
		opensearch-notifications/notifications.yml \
		opensearch-observability/observability.yml \
		opensearch-reports-scheduler/reports-scheduler.yml

BINS=		opensearch opensearch-cli opensearch-env \
		opensearch-env-from-file opensearch-keystore \
		opensearch-node opensearch-plugin \
		opensearch-shard

# the plugins of the bundle this port installs, and those it leaves out (above)
OPENSEARCH_PLUGINS= \
		opensearch-alerting opensearch-anomaly-detection \
		opensearch-asynchronous-search \
		opensearch-cross-cluster-replication opensearch-custom-codecs \
		opensearch-geospatial opensearch-index-management \
		opensearch-job-scheduler opensearch-knn opensearch-ml \
		opensearch-neural-search opensearch-notifications \
		opensearch-notifications-core opensearch-observability \
		opensearch-reports-scheduler opensearch-security-analytics \
		opensearch-sql
OPENSEARCH_PLUGINS_OUT= \
		opensearch-performance-analyzer opensearch-security

# the native libraries of opensearch-knn in the bundle, out (above): faiss and
# nmslib, with the libgomp of GCC, built for Linux
KNN_NATIVE_LIBS=	libgomp.so.1 libopensearchknn_common.so libopensearchknn_faiss.so libopensearchknn_nmslib.so

# the two jars of opensearch-ml with the native code of its local models, out
# (above)
ML_NATIVE_JARS=	onnxruntime_gpu-1.14.0.jar tokenizers-0.21.0.jar

# the jars of netty of the bundle: those of modules/transport-netty4 (the HTTP
# and transport ports) alone (opensearch-ml of 2.11.1 has none)
NETTY_JARS=	netty-buffer netty-codec netty-codec-http netty-common \
		netty-handler netty-resolver netty-transport \
		netty-transport-native-unix-common
NETTY_BUNDLED=	4.1.100.Final

# the appenders and loggers of the config/log4j2.properties of the tarball
OS_LOG4J=	appender.console appender.deprecation_rolling \
		appender.deprecation_rolling_old appender.header_warning \
		appender.index_indexing_slowlog_rolling \
		appender.index_indexing_slowlog_rolling_old \
		appender.index_search_slowlog_rolling \
		appender.index_search_slowlog_rolling_old appender.rolling \
		appender.rolling_old appender.task_detailslog_rolling \
		appender.task_detailslog_rolling_old logger.deprecation \
		logger.index_indexing_slowlog logger.index_search_slowlog_rolling \
		logger.task_detailslog_rolling

SEARCHUSER?=	opensearch
SEARCHGROUP?=	${SEARCHUSER}
USERS=		${SEARCHUSER}
GROUPS=		${SEARCHGROUP}

SUB_FILES=	pkg-install pkg-message
SUB_LIST=	ETCDIR=${ETCDIR} \
		JAVA_HOME=${JAVA_HOME} \
		SEARCHGROUP=${SEARCHGROUP}

post-patch:
	# the plugins: those of the bundle this was written for, without the ones
	# left out (above), with their configuration and tools
	@[ "$$(cd ${WRKSRC}/plugins && ls | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" = "$$(echo ${OPENSEARCH_PLUGINS} ${OPENSEARCH_PLUGINS_OUT} | ${TR} ' ' '\n' | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" ] || \
		{ ${ECHO_MSG} "plugins of the bundle: not those this port was written for: $$(cd ${WRKSRC}/plugins && ls | ${TR} '\n' ' ')"; ${FALSE}; }
.for p in ${OPENSEARCH_PLUGINS_OUT}
	@${RM} -r ${WRKSRC}/plugins/${p} ${WRKSRC}/config/${p} ${WRKSRC}/bin/${p}
.endfor
	# opensearch-knn without its native libraries (KNN_NATIVE_LIBS: those of
	# the bundle, then gone with their directory)
	@[ "$$(cd ${WRKSRC}/plugins/opensearch-knn/lib && ls | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" = "$$(echo ${KNN_NATIVE_LIBS} | ${TR} ' ' '\n' | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" ] || \
		{ ${ECHO_MSG} "plugins/opensearch-knn/lib: not the libraries this port takes out: $$(cd ${WRKSRC}/plugins/opensearch-knn/lib && ls | ${TR} '\n' ' ')"; ${FALSE}; }
	@${RM} -r ${WRKSRC}/plugins/opensearch-knn/lib
	@${RM} -r ${WRKSRC}/performance-analyzer-rca
	@[ "$$(cd ${WRKSRC}/plugins && ls | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" = "$$(echo ${OPENSEARCH_PLUGINS} | ${TR} ' ' '\n' | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" ] && \
		[ "$$(cd ${WRKSRC}/config && ${FIND} . -type f ! -name '*.orig' ! -name '*.bak' | ${SED} 's|^\./||' | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" = "$$(echo ${CONFIG_FILES} ${PLUGINS_CONFIG_FILES} | ${TR} ' ' '\n' | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" ] && \
		[ -z "$$(${FIND} ${WRKSRC}/lib ${WRKSRC}/modules ${WRKSRC}/plugins \( -name '*.so' -o -name '*.so.*' -o -name '*.dylib' -o -name '*.dll' -o -name '*.sh' -o -type l \) -print)" ] || \
		{ ${ECHO_MSG} "plugins and config after the removal: not those of the port: $$(cd ${WRKSRC}/plugins && ls | ${TR} '\n' ' '); config: $$(cd ${WRKSRC}/config && ${FIND} . -type f | ${TR} '\n' ' ')"; ${FALSE}; }
	# opensearch-ml without the jars of the native code of its local models
	# (ML_NATIVE_JARS): those two there, then gone, and nothing else
	@cd ${WRKSRC}/plugins/opensearch-ml && ls | LC_ALL=C ${SORT} > ${WRKDIR}/ml-files.bundle && \
		for j in ${ML_NATIVE_JARS}; do [ -f $$j ] || { ${ECHO_MSG} "plugins/opensearch-ml: no $$j, which this port takes out"; exit 1; }; done && \
		${RM} ${ML_NATIVE_JARS} && \
		[ "$$(ls | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" = "$$(${GREP} -v -x -F ${ML_NATIVE_JARS:S/^/-e /} ${WRKDIR}/ml-files.bundle | ${TR} '\n' ' ')" ] && \
		[ $$(ls | wc -l) -eq $$(($$(wc -l < ${WRKDIR}/ml-files.bundle) - 2)) ] && \
		! ls | ${GREP} -q -e '^onnxruntime_gpu' -e '^tokenizers-' || \
		{ ${ECHO_MSG} "plugins/opensearch-ml: not the files of the bundle without ${ML_NATIVE_JARS}: $$(ls | ${TR} '\n' ' ')"; ${FALSE}; }
	# netty: the jars of the bundle this port was written for (above)
	@[ "$$(cd ${WRKSRC}/modules/transport-netty4 && LC_ALL=C ls netty-*.jar | ${TR} '\n' ' ')" = "${NETTY_JARS:O:S/$/-${NETTY_BUNDLED}.jar/} " ] && \
		[ -z "$$(cd ${WRKSRC} && ${FIND} lib plugins modules -name 'netty-*.jar' ! -path 'modules/transport-netty4/*')" ] || \
		{ ${ECHO_MSG} "netty of the bundle: not the jars this port was written for: $$(${FIND} ${WRKSRC} -name 'netty-*.jar' | ${SED} 's|^${WRKSRC}/||' | ${TR} '\n' ' ')"; ${FALSE}; }
	# the JNA of devel/jna instead (do-install)
	@[ "$$(cd ${WRKSRC}/lib && ls jna-*.jar)" = "jna-5.13.0.jar" ] || \
		{ ${ECHO_MSG} "lib: not the jna-5.13.0.jar this port was written for: $$(cd ${WRKSRC}/lib && ls jna*)"; ${FALSE}; }
	@${RM} ${WRKSRC}/lib/jna-*.jar
	# and its native library loaded by the launcher from the file of devel/jna,
	# that of the RUN_DEPENDS above (files/patch-bin_opensearch: after the
	# options of jvm.options)
	@${REINPLACE_CMD} -e 's|%%LOCALBASE%%|${LOCALBASE}|g' ${WRKSRC}/bin/opensearch
	@[ "$$(${GREP} -c -F -x -e '    -Djna.boot.library.path=${LOCALBASE}/lib/jna \' \
		-e '    -Djna.nounpack=true \' ${WRKSRC}/bin/opensearch)" = 4 ] || \
		{ ${ECHO_MSG} "bin/opensearch: not the JNA of devel/jna in its two starts: $$(${GREP} -n 'jna' ${WRKSRC}/bin/opensearch | ${TR} '\n' ' ')"; ${FALSE}; }
	# nothing of JNA in config/jvm.options (the launcher puts -Djna.nosys=true
	# first)
	@! ${GREP} -v '^#' ${WRKSRC}/config/jvm.options | ${GREP} -q -i -e 'jna' -e '%%' || \
		{ ${ECHO_MSG} "config/jvm.options: JNA or %% there: $$(${GREP} -v '^#' ${WRKSRC}/config/jvm.options | ${GREP} -i -e 'jna' -e '%%' | ${TR} '\n' ' ')"; ${FALSE}; }
	# files/patch-config_jvm.options: the paths, and what it sets; the line for
	# JDK 18 and later, which JDK 21 takes (its warnings go into the console log
	# of the rc script), that for JDK 20 alone (20:, the bundle's), and no other
	# line of a version past 17
	@! ${GREP} -q '^[0-9:-]*-XX:[+]*HeapDump' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^-XX:+ExitOnOutOfMemoryError$$' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^-XX:ErrorFile=/var/log/opensearch/hs_err_pid%p\.log$$' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^-XX:ReplayDataFile=/var/log/opensearch/replay_pid%p\.log$$' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^-XX:+PerfDisableSharedMem$$' ${WRKSRC}/config/jvm.options && \
		! ${GREP} -E -q '^[0-9:-]*-(Xlog|Xloggc|XX:[^ ]*GC(Log|Details|DateStamps|ApplicationStoppedTime)|XX:+PrintTenuringDistribution)' ${WRKSRC}/config/jvm.options && \
		! ${GREP} -v '^#' ${WRKSRC}/config/jvm.options | ${GREP} -E -q '(=|:)(logs/|data$$)' && \
		${GREP} -q '^11-:-XX:+UseG1GC$$' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^-Djava\.io\.tmpdir=\$${OPENSEARCH_TMPDIR}$$' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^-Xms31g$$' ${WRKSRC}/config/jvm.options && ${GREP} -q '^-Xmx31g$$' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^18-:-Djava\.security\.manager=allow$$' ${WRKSRC}/config/jvm.options && \
		${GREP} -q '^20:--add-modules=jdk\.incubator\.vector$$' ${WRKSRC}/config/jvm.options && \
		[ "$$(${GREP} -c -E '^(1[89]|2[0-9])-?:' ${WRKSRC}/config/jvm.options)" = 2 ] || \
		{ ${ECHO_MSG} "config/jvm.options: not the options of files/patch-config_jvm.options"; ${FALSE}; }
	# config/opensearch.yml: the paths of the official port
	@${GREP} -q '^path\.data: /var/db/opensearch$$' ${WRKSRC}/config/opensearch.yml && \
		${GREP} -q '^path\.logs: /var/log/opensearch$$' ${WRKSRC}/config/opensearch.yml && \
		[ "$$(${GREP} -v -e '^#' -e '^$$' ${WRKSRC}/config/opensearch.yml | ${TR} '\n' ' ')" = "path.data: /var/db/opensearch path.logs: /var/log/opensearch " ] || \
		{ ${ECHO_MSG} "config/opensearch.yml: not the settings of files/patch-config_opensearch.yml alone: $$(${GREP} -v -e '^#' -e '^$$' ${WRKSRC}/config/opensearch.yml | ${TR} '\n' ' ')"; ${FALSE}; }
	# No JVM of the scripts leaves /tmp/hsperfdata_<user>: -XX:-UsePerfData for the
	# small ones (the probe of CDS and the check of the Java version of
	# bin/opensearch-env, the parser of jvm.options of bin/opensearch: files/
	# patch-bin_opensearch) and for the tools (the OPENSEARCH_JAVA_OPTS of
	# bin/opensearch-cli, which every tool runs, the check of the keystore of each
	# start too); the server has -XX:+PerfDisableSharedMem in jvm.options. The
	# java of FreeBSD for bin/opensearch-env without JAVA_HOME: that of this port's
	# JDK (it named /usr/local/bin/java, of javavmwrapper, which our openjdk21
	# does not install). And no /tmp/opensearch-<number> of every start: the
	# TempDirectory of bin/opensearch is replaced (files/patch-bin_opensearch); the
	# tools do not use OPENSEARCH_TMPDIR, their java.io.tmpdir stays /tmp (the
	# copy of the zip of opensearch-plugin install, which it removes itself at
	# its end; tools/opensearch-test.sh installs one).
	@${REINPLACE_CMD} -e 's|^if \[\[ "\$$("\$$JAVA" -version 2>/dev/null)" =~ "Unable to map CDS archive" \]\]; then$$|if [[ "$$("$$JAVA" -XX:-UsePerfData -version 2>/dev/null)" =~ "Unable to map CDS archive" ]]; then|' \
		-e 's|^"\$$JAVA" "\$$XSHARE" -cp "\$$OPENSEARCH_CLASSPATH" org\.opensearch\.tools\.java_version_checker\.JavaVersionChecker$$|"$$JAVA" "$$XSHARE" -XX:-UsePerfData -cp "$$OPENSEARCH_CLASSPATH" org.opensearch.tools.java_version_checker.JavaVersionChecker|' \
		-e 's|^    JAVA="/usr/local/bin/java"$$|    JAVA="${JAVA_HOME}/bin/java"|' \
		${WRKSRC}/bin/opensearch-env
	@${REINPLACE_CMD} -e 's|^OPENSEARCH_JAVA_OPTS="-Xms4m -Xmx64m -XX:+UseSerialGC \$${OPENSEARCH_JAVA_OPTS}"$$|OPENSEARCH_JAVA_OPTS="-Xms4m -Xmx64m -XX:+UseSerialGC -XX:-UsePerfData $${OPENSEARCH_JAVA_OPTS}"|' \
		${WRKSRC}/bin/opensearch-cli
	@cd ${WRKSRC}/bin && \
		[ "$$(${GREP} -l '"\$$JAVA"' ${BINS} | ${TR} '\n' ' ')" = "opensearch opensearch-cli opensearch-env " ] && \
		! ${GREP} -h '"\$$JAVA"' ${BINS} | ${GREP} -q -v -E '^(if \[ ! -x "\$$JAVA" \]; then|if \[\[ "\$$\("\$$JAVA" -XX:-UsePerfData -version 2>/dev/null\)" =~ .*|"\$$JAVA" "\$$XSHARE" -XX:-UsePerfData -cp .*|OPENSEARCH_JAVA_OPTS=`export OPENSEARCH_TMPDIR; "\$$JAVA" "\$$XSHARE" -XX:-UsePerfData -cp .*| *"\$$JAVA" \\)$$' && \
		[ "$$(${GREP} -c '^ *"\$$JAVA" \\$$' opensearch)" = 2 ] && \
		[ "$$(${GREP} -c '^ *"\$$JAVA" \\$$' opensearch-cli)" = 1 ] && \
		${GREP} -q '^OPENSEARCH_JAVA_OPTS="-Xms4m -Xmx64m -XX:+UseSerialGC -XX:-UsePerfData \$${OPENSEARCH_JAVA_OPTS}"$$' opensearch-cli && \
		${GREP} -q '^    JAVA="${JAVA_HOME}/bin/java"$$' opensearch-env && \
		${GREP} -q '^  OPENSEARCH_TMPDIR=/tmp/opensearch$$' opensearch && \
		! ${GREP} -q -e '>(' -e '^export TMPDIR=' opensearch && \
		! ${GREP} -q -e 'launchers\.TempDirectory' -e '/usr/local/bin/java' ${BINS} || \
		{ ${ECHO_MSG} "bin: not the JVMs this port gives -XX:-UsePerfData, the java of opensearch-env, the TempDirectory of bin/opensearch is not replaced, or bin/opensearch filters its output (a process substitution): $$(${GREP} -h -e '"\$$JAVA"' -e 'TempDirectory' -e 'bin/java' ${BINS} | ${TR} '\n' '|')"; ${FALSE}; }
	# config/log4j2.properties: that of the tarball, which has to be the one this was
	# written for (its appenders and loggers), with its lines continued by a
	# backslash joined, and files/log4j2-rollover.properties in place of its lines
	# of rollover
	@${AWK} '{ if (sub(/\\$$/, "")) { printf "%s", $$0; c = 1; next } if (c) sub(/^[ \t]+/, ""); c = 0; print }' \
		${WRKSRC}/config/log4j2.properties > ${WRKDIR}/log4j2.properties.joined
	@${MV} ${WRKDIR}/log4j2.properties.joined ${WRKSRC}/config/log4j2.properties
	@! ${GREP} -q '\\$$' ${WRKSRC}/config/log4j2.properties && \
		[ "$$(${SED} -n -E 's/^(appender|logger)\.([a-z0-9_]+)\.name *=.*/\1.\2/p' ${WRKSRC}/config/log4j2.properties | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" = "${OS_LOG4J:O} " ] || \
		{ ${ECHO_MSG} "config/log4j2.properties of the tarball: its appenders and loggers are not those files/log4j2-rollover.properties was written for: $$(${SED} -n -E 's/^(appender|logger)\.([a-z0-9_]+)\.name *=.*/\1.\2/p' ${WRKSRC}/config/log4j2.properties | LC_ALL=C ${SORT} | ${TR} '\n' ' ')"; ${FALSE}; }
	@${REINPLACE_CMD} -E -e '/^appender\.[a-z0-9_]+\.(filePattern|policies|strategy)[. ]/d' ${WRKSRC}/config/log4j2.properties
	@${CAT} ${FILESDIR}/log4j2-rollover.properties >> ${WRKSRC}/config/log4j2.properties
	@[ "$$(${GREP} -c '^appender\.[a-z0-9_]*\.filePattern = .*\.%i\.rolled$$' ${WRKSRC}/config/log4j2.properties)" = 10 ] && \
		[ "$$(${GREP} -c '^appender\.[a-z0-9_]*\.filePattern' ${WRKSRC}/config/log4j2.properties)" = 10 ] && \
		[ "$$(${GREP} -c '^appender\.[a-z0-9_]*\.type = RollingFile$$' ${WRKSRC}/config/log4j2.properties)" = 10 ] && \
		[ "$$(${GREP} -c '^appender\.[a-z0-9_]*\.strategy\.action\.type = Delete$$' ${WRKSRC}/config/log4j2.properties)" = 10 ] && \
		! ${GREP} -v '^#' ${WRKSRC}/config/log4j2.properties | ${GREP} -E -q 'TimeBasedTriggeringPolicy|\.gz|%d\{yyyy|IfAccumulatedFileSize|fileIndex' && \
		${GREP} -q '^rootLogger\.level = info$$' ${WRKSRC}/config/log4j2.properties || \
		{ ${ECHO_MSG} "config/log4j2.properties: not the rollover of files/log4j2-rollover.properties alone"; ${FALSE}; }

do-install:
	${MKDIR} ${STAGEDIR}${ETCDIR}
.for f in ${CONFIG_FILES}
	${INSTALL_DATA} ${WRKSRC}/config/${f} ${STAGEDIR}${ETCDIR}/${f}.sample
.endfor
.for f in ${PLUGINS_CONFIG_FILES}
	${MKDIR} ${STAGEDIR}${ETCDIR}/${f:H}
	${INSTALL_DATA} ${WRKSRC}/config/${f} ${STAGEDIR}${ETCDIR}/${f}.sample
.endfor
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/opensearch/bin
.for f in ${BINS}
	${INSTALL_SCRIPT} ${WRKSRC}/bin/${f} ${STAGEDIR}${PREFIX}/lib/opensearch/bin
.endfor
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/opensearch/extensions
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/opensearch/lib
	(cd ${WRKSRC}/ && ${COPYTREE_SHARE} "lib modules plugins" ${STAGEDIR}${PREFIX}/lib/opensearch/)
	${MKDIR} ${STAGEDIR}${PREFIX}/libexec/opensearch
	${INSTALL} -lrs ${STAGEDIR}${ETCDIR} ${STAGEDIR}${PREFIX}/lib/opensearch/config
	${LN} -sf ${JAVAJARDIR}/jna.jar ${STAGEDIR}${PREFIX}/lib/opensearch/lib/jna.jar

post-install:
	# JNA: a link to the jna.jar of devel/jna, no other JNA; the plugins and the
	# netty of the bundle; the rc script on the OpenJDK 21 of the dependency (its
	# file of the work directory: install-rc-script puts it into the stage
	# directory after post-install)
	@[ "$$(readlink ${STAGEDIR}${PREFIX}/lib/opensearch/lib/jna.jar)" = "${JAVAJARDIR}/jna.jar" ] && \
		! ls ${STAGEDIR}${PREFIX}/lib/opensearch/lib/jna-*.jar > /dev/null 2>&1 || \
		{ ${ECHO_MSG} "lib/jna.jar is not the link to ${JAVAJARDIR}/jna.jar alone"; ${FALSE}; }
	@[ "$$(cd ${STAGEDIR}${PREFIX}/lib/opensearch/plugins && ls | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" = "$$(echo ${OPENSEARCH_PLUGINS} | ${TR} ' ' '\n' | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" ] && \
		[ -z "$$(cd ${STAGEDIR}${PREFIX}/lib/opensearch/plugins/opensearch-ml && ls ${ML_NATIVE_JARS} 2>/dev/null)" ] && \
		[ "$$(cd ${STAGEDIR}${PREFIX}/lib/opensearch && ${FIND} . -name 'netty-*.jar' | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" = "$$(for j in ${NETTY_JARS:O}; do printf './modules/transport-netty4/%s-${NETTY_BUNDLED}.jar ' $$j; done)" ] || \
		{ ${ECHO_MSG} "lib/opensearch: not the plugins of the port or the netty of the bundle"; ${FALSE}; }
	@[ "${JAVA_HOME}" = "${LOCALBASE}/openjdk21" ] && \
		${GREP} -q 'opensearch_java_home="${LOCALBASE}/openjdk21"' ${WRKDIR}/opensearch || \
		{ ${ECHO_MSG} "rc.d/opensearch: opensearch_java_home is not ${LOCALBASE}/openjdk21 (JAVA_HOME ${JAVA_HOME})"; ${FALSE}; }
	@${GREP} -q '^export OPENSEARCH_JAVA_OPTS="-Xms$${_heap} -Xmx$${_heap}"$$' ${WRKDIR}/opensearch && \
		${GREP} -q '_facts="$$(opensearch_memory_facts "$${opensearch_config}/opensearch.yml")"' ${WRKDIR}/opensearch && \
		${GREP} -q '^    _heap="$${opensearch_heap}"$$' ${WRKDIR}/opensearch && \
		${GREP} -q '^export OPENSEARCH_TMPDIR="$${opensearch_tmpdir}"$$' ${WRKDIR}/opensearch && \
		${GREP} -q 'opensearch_security_settings "$${_yml}"' ${WRKDIR}/opensearch && \
		${GREP} -q -x '    opensearch_owners' ${WRKDIR}/opensearch && \
		${GREP} -q -x '    opensearch_keystore' ${WRKDIR}/opensearch && \
		${GREP} -q -F 'OPENSEARCH_JAVA_OPTS= ${PREFIX}/lib/opensearch/bin/opensearch-keystore $${_c}' ${WRKDIR}/opensearch && \
		[ "$$(${GREP} -c '^[[:space:]]*command_args="-d --pidfile=\$${pidfile} > \$${_consolelog} 2>&1"$$' ${WRKDIR}/opensearch)" = 2 ] && \
		${SH} -n ${WRKDIR}/opensearch || \
		{ ${ECHO_MSG} "rc.d/opensearch: no heap of opensearch_heap or of the roles of the node, no OPENSEARCH_TMPDIR, no check of the settings of the security plugin, no warning on the owners of the configuration or no keystore of root, no console log of a start (with profiles too), or not a script of sh"; ${FALSE}; }
	# pkg-install: ETCDIR made before the extraction when it is not there,
	# root:${SEARCHGROUP} 0750 (above)
	@${GREP} -q -F 'etc="$${PKG_ROOTDIR%/}${ETCDIR}"' ${WRKDIR}/pkg-install && \
		${GREP} -q -F 'groupshow ${SEARCHGROUP} ' ${WRKDIR}/pkg-install && \
		${GREP} -q -F '/usr/bin/install -d -o root -g "$${gid}" -m 0750 "$${etc}"' ${WRKDIR}/pkg-install && \
		! ${GREP} -q '%%' ${WRKDIR}/pkg-install && ${SH} -n ${WRKDIR}/pkg-install || \
		{ ${ECHO_MSG} "pkg-install: no ETCDIR made before the extraction, root:${SEARCHGROUP} 0750, or not a script of sh"; ${FALSE}; }
.for f in ${CONFIG_FILES} ${PLUGINS_CONFIG_FILES}
	${ECHO} "@sample(root,${SEARCHGROUP},640) ${ETCDIR}/${f}.sample" >> ${TMPPLIST}
.endfor
	${FIND} -s ${STAGEDIR}${PREFIX}/lib/opensearch -not -type d | LC_ALL=C ${SORT} | \
		${SED} -e 's#^${STAGEDIR}${PREFIX}/##' >> ${TMPPLIST}
	${ECHO} "@dir lib/opensearch/extensions" >> ${TMPPLIST}
	${ECHO} "@dir lib/opensearch/plugins" >> ${TMPPLIST}
	${ECHO} "@dir libexec/opensearch" >> ${TMPPLIST}
.for d in ${PLUGINS_CONFIG_FILES:H:O:u}
	${ECHO} "@dir(root,${SEARCHGROUP},0750) ${ETCDIR}/${d}" >> ${TMPPLIST}
.endfor
	${ECHO} "@dir(root,${SEARCHGROUP},0750) ${ETCDIR}/" >> ${TMPPLIST}

.include <bsd.port.mk>
