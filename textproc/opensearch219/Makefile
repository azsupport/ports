# textproc/opensearch219 of azsupport/ports: OpenSearch 2.19.8, in the place of the
# official textproc/opensearch219 (its origin, as www/apache24), for the migration
# of aZ's cluster of 2.17.1 to 3.x (aZ, 12.11.2026: 3.x upgrades from 2.19 alone).
# Ahead of the official port, at 2.19.6 in the pinned tree and in freebsd-ports
# main (12.11.2026, and still 26.11.2026), since 2.19.7, for a vulnerability
# that touches aZ (the rule: a release ahead of its port for such a one; aZ,
# 12.11.2026): his sites give the text of their visitors to query_string, and up
# to 2.19.6 a query_string with deeply nested parentheses overflows the stack of
# the classic query parser of Lucene, which recurses at each one (upstream's
# test: 15000, 30011 characters, within the 32000 of
# search.query.max_query_string_length), and OpenSearch halts at the
# StackOverflowError (OpenSearchUncaughtExceptionHandler, exit 126) on every node
# that parses it for a shard; 2.19.7 rejects such a query, with
# search.query.max_query_nesting_depth (200; upstream #22477, #22854).
# tools/opensearch-test.sh sends it as its last check (rejected, the node up).
# CVE-2025-9624 (a query_string of nested clauses that exhausted the node)
# is fixed since 2.19.4, by search.query.max_query_string_length (32000 by
# default). What else 2.19.7 fixes (its release notes, the commits of its branch
# after 2.19.6):
#   OpenSearch: simple_query_string nested as deep (CVE-2026-63144) and the
#        determinization of regexp and query_string with a
#        max_determinized_states of the request (CVE-2026-63136, a heap
#        exhausted) bounded (#22560); unbounded recursion in the deserialization
#        of JSON and of the transport (#22427: opensearch.xcontent.depth.max and
#        opensearch.stream.depth.max, 1000); scroll_id validated (#22401, an OOM
#        from a crafted one); the determinization of the regexp and fuzzy options
#        of the completion suggester bounded (#22925); no partial templates of
#        Mustache in search templates (#22440); base_path of an fs repository
#        within path.repo (#22381); the snapshots of hot_threads bounded
#        (#23144); out-of-range thresholds of WLM refused (#22678); a request
#        body in zstd, which it cannot decode, answered (#23324); netty
#        4.1.139.Final, Jackson 2.18.9, Log4j 2.25.5, bc-fips 2.1.3 (CVEs of
#        each);
#   plugins: alerting, the unbounded growth of the memory of doc-level monitors
#        (alerting#2244); job-scheduler, the query of its sweep of job metadata
#        (job-scheduler#912); security-analytics, an authorization bypass with
#        the security plugin (security-analytics#1768; this package has none);
#        ml-commons, bc-fips, httpcore5 5.4.3 and httpclient5 5.6.4 (CVEs;
#        ml-commons#5115); Jackson 2.18.9 in flow-framework.
# The bundle of 2.19.7 differs from that of 2.19.6 in its jars alone: the same
# plugins, modules, config and bin.
# 2.19.8, a release of the same branch with fixes of security (aZ, 22.11.2026:
# within one branch, a release with a fix of security is taken), fixes (its
# release notes, the commits of its branch after 2.19.7 and of the plugins
# after 2.19.7.0):
#   OpenSearch: Jackson 2.18.12 (CVE-2026-68495 and CVE-2026-68496, the
#        maxNameLength of the parsers of CBOR and Smile never checked: the
#        request bodies in those formats of any client that reaches the HTTP
#        port; CVE-2026-89407, a ReDoS of NumberInput.looksLikeValidNumber();
#        CVE-2026-89425, an unbounded error token of UTF8DataInputJsonParser)
#        and zstd-jni 1.5.7-25 (CVE-2026-87795, CVE-2026-87823,
#        CVE-2026-87824, CVE-2026-87825, CVE-2026-87877, CVE-2026-89045,
#        CVE-2026-90560 and CVE-2026-90852: reads out of bounds, uses after
#        free and an endless loop of its native code, with the arguments of
#        the Java code that calls it, the codec zstd and compression; its jar
#        has a native library of FreeBSD for amd64, which runs here:
#        freebsd/amd64/libzstd-jni-1.5.7-25.so, of FreeBSD clang 13.0.0, with
#        libc.so.7 and libthr.so.3) (#23629); the parameters of the min_hash
#        filter bounded (#23374, an OOM); netty 4.1.141.Final (#23490,
#        #23667); OpenTelemetry 1.67.0 (#23363); ptrace and the system calls
#        that read the memory of other processes blocked by its system call
#        filter (#23494: seccomp, Linux alone); the JDK of the bundle
#        21.0.13.1 (not installed);
#   plugins: Jackson 2.18.12 in anomaly-detection, flow-framework,
#        observability and reports-scheduler; zstd-jni 1.5.7-25 in
#        custom-codecs (custom-codecs#393); sql, the regular expressions of the
#        parse command of PPL bounded by a configurable limit of matching
#        (sql#5922), and Guava 33.7.2-jre in its build (sql#5919,
#        CVE-2026-102554: the deserialization of Java of CompactHashMap,
#        CompactHashSet and MapMakerInternalMap); the bundle has no Guava of
#        sql, which runs on the guava-32.1.3-jre of opensearch-job-scheduler,
#        the plugin it extends, as in 2.19.7, and its checker-qual-3.37.0 and
#        jsr305-3.0.2 are j2objc-annotations-3.1 and jspecify-1.0.1; the
#        others, their versions alone.
# The bundle of 2.19.8 differs from that of 2.19.7 in its jars alone (the
# lists of distinfo.yml, runs 43269168558 and 45866537104): the same plugins
# and modules, the same names and sizes of every other file but those of its JDK
# and of opensearch-performance-analyzer (neither installed), and the files this
# port patches or installs from config and bin (jvm.options,
# log4j2.properties, opensearch.yml, the scripts of bin, the configuration of
# the plugins, rule_categories.json) the same as in 2.19.7.
# Every decision of textproc/opensearch217 holds, with its files: its patches
# apply to the bundles of 2.19.7 and 2.19.8 as they are (jvm.options,
# log4j2.properties, opensearch.yml and the scripts of bin are the same files as
# in 2.17.1), and its rc script and its rollover of the logs are the same. On
# OpenJDK 21, java/openjdk21 of ours (headless; aZ, 12.11.2026: one JDK for
# opensearch217, opensearch219, 3.x, which needs 21 at least, and
# elasticsearch6), the JDK of the bundle (Temurin 21.0.13.1 in 2.19.8) and of
# the official port: OpenSearch 2.19 runs on 11, 17 and 21, and not on 24 and
# later (JEP 486: those JDKs refuse the Security Manager that OpenSearch 2.x
# installs at its start,
# System.setSecurityManager of bootstrap/OpenSearch.java and Security.java, and
# the -Djava.security.manager=allow of its launcher and jvm.options). USES=java
# with JAVA_VERSION 21 gives the rc script ${LOCALBASE}/openjdk21, and
# bin/opensearch-env takes it when JAVA_HOME is not set (it looked for
# /usr/local/bin/java on FreeBSD, the javavmwrapper our JDKs do not have), so
# the tools run by hand without JAVA_HOME; the JDK of the bundle is not
# installed. JNA of devel/jna of this tree, as the official port: lib/jna.jar a
# link to its jna.jar, the bundled jna-5.13.0.jar out; devel/jna is ours (no
# X11 and JAWT, the libffi of azbsd), the one jna of a server for
# elasticsearch6 and opensearch both (aZ, 30.11.2026), and the launcher loads
# its native library from the file of that package, lib/jna/libjnidispatch.so
# (as for elasticsearch6 and opensearch217: -Djna.boot.library.path and
# -Djna.nounpack, after the options of jvm.options and the -Djna.nosys=true the
# launcher of OpenSearch puts first, which they make of no matter: nothing
# unpacked or listed in OPENSEARCH_TMPDIR at a start; the jvm.options of an
# earlier package or of the official one changes nothing). pkg takes any jna of
# that name for the dependency: the official jna, of the same name and version
# but without that file, satisfied it on a server where it was installed (aZ,
# 29.11.2026: a node of OpenSearch 2.17.1 stopped at its bootstrap checks,
# without mlockall and the system call filter). So files/pkg-install stops the
# install of the package when the file is not there, a conflict with the
# command that puts our jna in the place of the other (aZ, 30.11.2026), and the
# rc script refuses a start without it.
#
# The plugins (aZ, 12.11.2026): those of the bundle, as the official port has
# them (its option PLUGINS, on by default) and as aZ's cluster runs them, so that
# a node of this port can take the place of one of his in the same cluster; out
# only the security plugin and what cannot run on FreeBSD, with what needs it,
# as textproc/opensearch217:
#   out: opensearch-security (aZ: not needed, connections without TLS and
#        without passwords; out of the package entirely, with its tools and the
#        demo certificates of its installer; the rc script refuses a start with a
#        setting of it in opensearch.yml, which OpenSearch would stop at as
#        unknown), opensearch-performance-analyzer (Linux only: /proc, /dev/shm
#        and its agent);
#   in:  those of textproc/opensearch217 (opensearch-knn without its native
#        libraries, KNN_NATIVE_LIBS below, and opensearch-neural-search, since
#        08.12.2026 as there, opensearch-alerting,
#        opensearch-anomaly-detection, opensearch-asynchronous-search,
#        opensearch-cross-cluster-replication, opensearch-custom-codecs,
#        opensearch-flow-framework, opensearch-geospatial,
#        opensearch-index-management, opensearch-job-scheduler, opensearch-ml,
#        opensearch-notifications, opensearch-notifications-core,
#        opensearch-observability, opensearch-reports-scheduler,
#        opensearch-security-analytics, opensearch-skills, opensearch-sql,
#        opensearch-system-templates, query-insights), and opensearch-ltr, the
#        one plugin of the bundle of 2.19 that 2.17.1 lacks (Learning to Rank,
#        of opensearch-learning-to-rank-base: Java; its conscrypt-openjdk-uber
#        2.5.2, BoringSSL for Linux, macOS and Windows, is a dependency its code
#        does not use); the modules of the server all, the same 20 as in 2.17.1.
#        opensearch-ml loads without native code: its remote models, connectors
#        to outside services, run; its local models need ONNX Runtime, the
#        tokenizers of DJL or PyTorch, native code of Linux, macOS and Windows,
#        and cannot be deployed here: the two jars of that code are left out, as
#        in textproc/opensearch217 (aZ, 12.11.2026, ML_NATIVE_JARS below:
#        onnxruntime_gpu-1.16.3.jar, ONNX Runtime with CUDA, 290 MiB, and
#        tokenizers-0.31.1.jar, the tokenizers of DJL, 17 MiB, 307 of the 368
#        MiB of the plugin; its policy names no jar); it extends
#        opensearch-job-scheduler since 2.19.
#   opensearch-security-analytics 2.19 imports its prepackaged rules from
#        <the configuration of OpenSearch>/opensearch-security-analytics/rules
#        (RuleIndices.importRules, the system property opensearch.path.conf;
#        2.17 read them from its jar): the 2326 rules of the bundle and
#        rule_categories.json are installed there, in ETCDIR, as files of the
#        package (the official port leaves them out).
# No jar of the bundle is replaced (aZ, 12.11.2026: the fixes that newer jars of
# the same lines would bring go to him as a list first): the code of OpenSearch,
# its plugins and their libraries is that of 2.19.8; post-patch checks that the
# jars of netty are those of the bundle this port was written for.
#
# No writes that are of no use (aZ, 11.11.2026, as for elasticsearch6 and
# opensearch217): no heap dump at an OutOfMemoryError
# (-XX:+ExitOnOutOfMemoryError instead), no GC log, nothing in /tmp: no
# /tmp/hsperfdata_opensearch (-XX:+PerfDisableSharedMem in jvm.options,
# -XX:-UsePerfData for the small JVMs of bin/opensearch-env and bin/opensearch
# and for the tools, bin/opensearch-cli), and the rc script sets
# OPENSEARCH_TMPDIR to the one /tmp/opensearch (opensearch_tmpdir of rc.conf),
# made anew at each start (TempDirectory of bin/opensearch replaced); no
# archives of old logs: the log files of the tarball stay as they are, each
# rolled at its size alone and the rolled file deleted at once
# (files/log4j2-rollover.properties). The fatal error files of the JVM in
# /var/log/opensearch, as the deb and rpm of OpenSearch. jvm.options for JDK 21
# (aZ, 12.11.2026): its two lines for JDKs past 17 take effect,
# 18-:-Djava.security.manager=allow and 20-:--add-modules=jdk.incubator.vector
# (the vector API, which Lucene 9.12 uses for its vectors), and nothing else in
# it or in the options of the launcher is deprecated or removed between 17 and
# 21; G1 stays (the OpenJDK of FreeBSD has no ZGC, and ZGC has no compressed
# oops: a heap of 31g would take more memory); Lucene opens its indices through
# MemorySegment on 21 (tools/opensearch-test.sh: its lines in the log). The
# warnings JDK 21 prints at each start for what OpenSearch 2.19 sets itself go
# into the console log of the rc script, with all that a start prints, as for
# textproc/opensearch217 (whose head says why): the four lines about
# System::setSecurityManager (it calls it), the one of the incubator module
# jdk.incubator.vector and the two of the COMPAT locale provider
# (-Djava.locale.providers=SPI,COMPAT of its launcher, kept: OpenSearch 2.x
# needs it for some patterns and locales of dates). The heap of a server:
# -Xms and -Xmx in OPENSEARCH_JAVA_OPTS, after jvm.options, so that jvm.options
# is one file for all (its 31g, below the cutoff of compressed oops near 32 GB,
# only for bin/opensearch started by hand; aZ, 12.11.2026, as for
# elasticsearch6; the tarball: 1g): opensearch_heap of rc.conf when it is set,
# else the rc script chooses it, as that of textproc/opensearch217 (aZ,
# 30.11.2026 10:51-11:01): 31g, and 6g on a node that holds no data and runs no
# ingest (node.data: false and node.ingest: false, or a node.roles without
# data, search and ingest); at most half of the RAM, shared by the profiles
# that are enabled; with bootstrap.memory_lock: true a start says when the
# memory would not be locked, with the sysctl that would lock it; "service
# opensearch heap" shows the heap, why, and the lock.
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
DISTVERSION=	2.19.9
DISTVERSIONSUFFIX=	-linux-x64
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	textproc java devel
MASTER_SITES=	https://artifacts.opensearch.org/releases/bundle/${PORTNAME}/${DISTVERSION}/
PKGNAMESUFFIX=	219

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
		opensearch-flow-framework opensearch-geospatial \
		opensearch-index-management opensearch-job-scheduler \
		opensearch-knn opensearch-ltr opensearch-ml \
		opensearch-neural-search opensearch-notifications \
		opensearch-notifications-core opensearch-observability \
		opensearch-reports-scheduler opensearch-security-analytics \
		opensearch-skills opensearch-sql opensearch-system-templates \
		query-insights
OPENSEARCH_PLUGINS_OUT= \
		opensearch-performance-analyzer opensearch-security

# the native libraries of opensearch-knn in the bundle, out (above): faiss and
# nmslib, with the libgomp of GCC, built for Linux
KNN_NATIVE_LIBS=	libgomp.so libgomp.so.1 libopensearchknn_common.so libopensearchknn_faiss.so \
		libopensearchknn_faiss_avx2.so libopensearchknn_faiss_avx512.so \
		libopensearchknn_faiss_avx512_spr.so libopensearchknn_nmslib.so libopensearchknn_util.so

# the two jars of opensearch-ml with the native code of its local models, out
# (above)
ML_NATIVE_JARS=	onnxruntime_gpu-1.16.3.jar tokenizers-0.31.1.jar

# the jars of netty of the bundle: those of modules/transport-netty4 (the HTTP
# and transport ports), and those of opensearch-ml (the client of the AWS SDK of
# its connectors)
NETTY_JARS=	netty-buffer netty-codec netty-codec-http netty-common \
		netty-handler netty-resolver netty-transport \
		netty-transport-native-unix-common
NETTY_BUNDLED=	4.1.141.Final
NETTY_ML=	netty-buffer-4.1.141.Final.jar netty-codec-4.1.141.Final.jar \
		netty-codec-http-4.1.141.Final.jar \
		netty-codec-http2-4.1.141.Final.jar \
		netty-common-4.1.141.Final.jar netty-handler-4.1.141.Final.jar \
		netty-nio-client-2.32.29.jar netty-resolver-4.1.141.Final.jar \
		netty-transport-4.1.141.Final.jar \
		netty-transport-classes-epoll-4.1.124.Final.jar \
		netty-transport-native-unix-common-4.1.141.Final.jar

# the prepackaged rules of opensearch-security-analytics in config/ (above): the
# rules and rule_categories.json
SA_RULES=	opensearch-security-analytics/rules
SA_RULES_COUNT=	2327

# the appenders and loggers of the config/log4j2.properties of the tarball
OS_LOG4J=	appender.console appender.deprecation_rolling \
		appender.deprecation_rolling_old appender.header_warning \
		appender.index_indexing_slowlog_rolling \
		appender.index_indexing_slowlog_rolling_old \
		appender.index_search_slowlog_rolling \
		appender.index_search_slowlog_rolling_old appender.rolling \
		appender.rolling_old appender.search_request_slowlog_json_appender \
		appender.search_request_slowlog_log_appender \
		appender.task_detailslog_rolling \
		appender.task_detailslog_rolling_old logger.deprecation \
		logger.index_indexing_slowlog logger.index_search_slowlog_rolling \
		logger.search_request_slowlog_logger logger.task_detailslog_rolling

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
	@[ "$$(cd ${WRKSRC}/plugins && ls | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" = "$$(echo ${OPENSEARCH_PLUGINS} | ${TR} ' ' '\n' | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" ] && \
		[ "$$(cd ${WRKSRC}/config && ${FIND} . -type f ! -name '*.orig' ! -name '*.bak' ! -path './${SA_RULES:H}/*' | ${SED} 's|^\./||' | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" = "$$(echo ${CONFIG_FILES} ${PLUGINS_CONFIG_FILES} | ${TR} ' ' '\n' | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" ] && \
		[ "$$(cd ${WRKSRC}/config && ${FIND} ${SA_RULES:H} -type f | wc -l | ${TR} -d ' ')" = ${SA_RULES_COUNT} ] && \
		[ -z "$$(cd ${WRKSRC}/config && ${FIND} ${SA_RULES:H} -type f | ${GREP} -v -E '^${SA_RULES}/(.*\.yml|rule_categories\.json)$$')" ] && \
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
		[ "$$(cd ${WRKSRC} && ${FIND} lib plugins modules -name 'netty-*.jar' ! -path 'modules/transport-netty4/*' | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" = "${NETTY_ML:O:S|^|plugins/opensearch-ml/|} " ] || \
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
	# files/patch-config_jvm.options: the paths, and what it sets; the two lines
	# for JDK 18 and later and 20 and later, which JDK 21 takes (their warnings
	# go into the console log of the rc script), and no other line of a version
	# past 17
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
		${GREP} -q '^20-:--add-modules=jdk\.incubator\.vector$$' ${WRKSRC}/config/jvm.options && \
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
	@[ "$$(${GREP} -c '^appender\.[a-z0-9_]*\.filePattern = .*\.%i\.rolled$$' ${WRKSRC}/config/log4j2.properties)" = 12 ] && \
		[ "$$(${GREP} -c '^appender\.[a-z0-9_]*\.filePattern' ${WRKSRC}/config/log4j2.properties)" = 12 ] && \
		[ "$$(${GREP} -c '^appender\.[a-z0-9_]*\.type = RollingFile$$' ${WRKSRC}/config/log4j2.properties)" = 12 ] && \
		[ "$$(${GREP} -c '^appender\.[a-z0-9_]*\.strategy\.action\.type = Delete$$' ${WRKSRC}/config/log4j2.properties)" = 12 ] && \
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
	(cd ${WRKSRC}/config && ${COPYTREE_SHARE} ${SA_RULES:H} ${STAGEDIR}${ETCDIR}/)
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
		[ "$$(cd ${STAGEDIR}${PREFIX}/lib/opensearch && ${FIND} . -name 'netty-*.jar' | LC_ALL=C ${SORT} | ${TR} '\n' ' ')" = "$$(for j in ${NETTY_JARS:O}; do printf './modules/transport-netty4/%s-${NETTY_BUNDLED}.jar ' $$j; done)${NETTY_ML:O:S|^|./plugins/opensearch-ml/|} " ] || \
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
	@[ "$$(${FIND} ${STAGEDIR}${ETCDIR}/${SA_RULES:H} -type f | wc -l | ${TR} -d ' ')" = ${SA_RULES_COUNT} ] || \
		{ ${ECHO_MSG} "${ETCDIR}/${SA_RULES}: not the ${SA_RULES_COUNT} rules of the bundle"; ${FALSE}; }
	${FIND} -s ${STAGEDIR}${PREFIX}/lib/opensearch ${STAGEDIR}${ETCDIR}/${SA_RULES:H} -not -type d | LC_ALL=C ${SORT} | \
		${SED} -e 's#^${STAGEDIR}${PREFIX}/##' >> ${TMPPLIST}
	${ECHO} "@dir lib/opensearch/extensions" >> ${TMPPLIST}
	${ECHO} "@dir lib/opensearch/plugins" >> ${TMPPLIST}
	${ECHO} "@dir libexec/opensearch" >> ${TMPPLIST}
.for d in ${PLUGINS_CONFIG_FILES:H:O:u}
	${ECHO} "@dir(root,${SEARCHGROUP},0750) ${ETCDIR}/${d}" >> ${TMPPLIST}
.endfor
	${ECHO} "@dir(root,${SEARCHGROUP},0750) ${ETCDIR}/" >> ${TMPPLIST}

.include <bsd.port.mk>
