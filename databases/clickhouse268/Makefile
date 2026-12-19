# databases/clickhouse268 of azsupport/ports in the place of the official databases/clickhouse
# (aZ, 19.12.2026 12:44: a port of ClickHouse of our own; the research before it:
# clickhouse/research/261219-port.md of azsupport/azsupport): ClickHouse 26.8, the long-term
# support branch (upstream support to the end of August 2027), built with these choices of aZ
# (19.12.2026 13:26-13:55):
# - 26.8.70.13-lts (19.12.2026), not the 26.8.21.10 of the official port, 48 releases behind and
#   open to CVE-2026-116366 (unauthenticated remote code execution, fixed in 26.8.36.3);
# - the libraries of ClickHouse bundled, as upstream builds them (aZ: «хорошо»), and only those
#   the server needs: -DENABLE_LIBRARIES=OFF (the minimum of upstream, its fast test), then
#   simdjson (the JSONExtract functions: without it they return defaults with no error),
#   fastops (exp, log, sigmoid, tanh: faster than libm, measured, below), jemalloc, NuRaft
#   and ClickHouse Keeper (ReplicatedMergeTree; aZ 13:32); not Rust, not the JIT, not the
#   tests, examples and fail points; ICU, vectorscan, simdutf, rapidjson and yaml-cpp off;
# - the OpenSSL of security/openssl of this tree, linked (rule of aZ, 12.12.2026: all SSL on
#   our port), instead of the OpenSSL 3.5.8 of ClickHouse, which misses the fixes of 3.5.9 and
#   3.5.10: files/patch-contrib_CMakeLists.txt and files/patch-contrib_openssl-cmake_CMakeLists.txt
#   make OpenSSL::Crypto and OpenSSL::SSL of its two libraries, the headers from a directory
#   with its openssl/ alone (not all of LOCALBASE/include, whose zstd.h and lz4.h would shadow
#   the bundled ones); ClickHouse loads its legacy provider at start (lib/ossl-modules/legacy.so
#   of security/openssl);
# - ClickHouse Keeper on FreeBSD, which upstream turns off there since December 2020 (NuRaft did
#   not build, and its listener of [::] took no IPv4 with net.inet6.ip6.v6only=1):
#   files/patch-contrib_NuRaft-freebsd, the fixes of ClickHouse/NuRaft pull request 225, and
#   NuRaft at e566c96a with files/patch-src_Coordination-keeper-fixes, the fixes of Keeper and
#   NuRaft of ClickHouse pull request 136170 (master 17.12.2026, backported to 26.10, 26.11 and
#   26.12, not to 26.8) carried over to 26.8 (aZ 13:55: «да»);
# - fastops (aZ 13:55: the faster wins, measured): exp and log of Float64 6.4 to 7.4 times
#   faster than the libm of FreeBSD 15.1 (1.2-1.5 ns a value against 8.6-9.1 ns, 10^8 values in
#   blocks of 65,536, clang 23, x86-64-v3 and v2), with an error up to 8.3e3 ULP (exp) and
#   4.1e7 ULP (log, near 1) against 0.9 ULP of libm; the official builds of ClickHouse have it,
#   so the results and the types (exp of a Float32 is a Float32) are those of the servers
#   moved here (jail.yml 50491223420, clickhouse/research/261219/fastops/);
# - the symbol table of bin/clickhouse kept, as upstream strips its packages (--strip-debug,
#   cmake/split_debug_symbols.cmake): the debug information goes, the names of the functions
#   stay. Why (aZ 13:55: «ладно, раз так, но это выглядит как костыль и рудимент»): ClickHouse
#   resolves its stack traces in the process itself, not with a debugger: the trace of a
#   crash and of every exception in its logs, system.stack_trace, system.trace_log and the
#   query profiler, and the functions addressToSymbol and demangle, which SQL of the servers
#   moved here call, read the symbol table of the binary; stripped, they give addresses
#   only. tools/debug-check.sh takes such a file by the annotation azbsd_symtab (below);
# - the rc.d scripts run the server and clickhouse-keeper in the foreground under daemon(8),
#   which restarts them (as the watchdog of ClickHouse does): with --daemon (a fork) or with
#   its watchdog (a fork when there is no terminal) the background threads of jemalloc do not
#   run on FreeBSD and the memory freed is not given back (ClickHouse issue 134408, 26.8 on
#   FreeBSD 14.5); CLICKHOUSE_WATCHDOG_ENABLE=0 turns the watchdog off, as the Docker image of
#   ClickHouse does;
# - no run dependency on bash (the official port has one): nothing installed runs it;
# - no docker-init (as the official port), no stubs of chdig (a part of Rust);
# - the advisories of the bundled libraries without a fixed release of ClickHouse closed here
#   (clickhouse/research/261219-bundled-cve.md of azsupport/azsupport): the LZMA2 encoder of XZ
#   Utils 5.8.3 (GHSA-vhhh-g38j-pr8q, files/patch-contrib_xz-GHSA-vhhh-g38j-pr8q, the fix of 5.8.5)
#   and the decoder of zxc 0.14.0, which any client that logs in reaches by the method byte of a
#   compressed block (ANT-2026-KJNQ7GD9, files/patch-contrib_zxc-ANT-2026-KJNQ7GD9, the fix of
#   1.1.0 made on 0.14.0; the codec ZXC stays); ClickStack, the interface of HyperDX at
#   /clickstack, whose handlebars and zod have advisories with no fixed release, kept but closed
#   (aZ 19.12.2026 18:50): a rule of the sample config.xml answers 404 on the HTTP and HTTPS ports
#   (files/patch-programs_server_config.xml) and the interserver port, for the replicas, no longer
#   serves it (files/patch-src_Server_HTTPHandlerFactory.cpp);
# - nothing sent out by the package itself, as the other ports of this tree have telemetry off:
#   the sample config.xml with send_crash_reports off (upstream turns it on there: the stack,
#   version and UUID of the server to crash.clickhouse.com on a crash); the pages of the server
#   load nothing into the browser from other hosts: /play and /jemalloc take the embedded uPlot
#   (files/patch-src_Server_WebUIRequestHandler.cpp, files/patch-programs_server_jemalloc.html),
#   and the binary viewer /binary, which loads Leaflet from cdnjs.cloudflare.com, is closed as
#   ClickStack is; the interface of ClickStack is a build of HyperDX of local mode, which turns
#   its own telemetry off (clickhouse/research/261219-port.md, section 12).
# Based on the FreeBSD ports. Changes: Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause)

PORTNAME=	clickhouse
DISTVERSIONPREFIX=	v
DISTVERSION=	26.8.70.13
DISTVERSIONSUFFIX=	-lts
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	databases
PKGNAMESUFFIX=	${DISTVERSION:C/^([0-9]+)\.([0-9]+)\..*/\1\2/}
DIST_SUBDIR=	${PORTNAME}

MAINTAINER=	github@azsupport.com
COMMENT=	Column-oriented OLAP database management system, 26.8 LTS
WWW=		https://clickhouse.com/

LICENSE=	Apache-2.0
LICENSE_FILE=	${WRKSRC}/LICENSE

ONLY_FOR_ARCHS=	amd64
ONLY_FOR_ARCHS_REASON=	the x86-64 levels of azsupport/ports only

# bash and the GNU find and grep: utils/list-licenses/list-licenses.sh, which the configure
# runs for the table system.licenses (cmake/tools.cmake)
BUILD_DEPENDS=	bash:shells/bash \
		gfind:misc/findutils \
		ggrep:textproc/gnugrep

USES=		cmake ninja ssl
USE_GITHUB=	yes
GH_ACCOUNT=	ClickHouse
GH_PROJECT=	ClickHouse
# the commit of the tag of DISTVERSION and the release it is of (below: the version of the
# build); a new DISTVERSION needs the commit of its tag
CLICKHOUSE_COMMIT=	cb63ae8d9cb2e276275507423f90f10b0308e3bc
CLICKHOUSE_COMMIT_OF=	26.8.70.13
# the submodules the build of the options below reads, at the commits of v26.8.70.13-lts
# (contrib/ of that tag; the list of ci/jobs/fast_test.py of upstream, but liburing, libfiu,
# yaml-cpp and Rust, and with fastops), NuRaft at e566c96a (above). The sysroot too, though a
# build on FreeBSD uses none of its files: CMakeLists.txt tells that the submodules are there by
# contrib/sysroot/README.md and stops without it ("Submodules are not initialized")
GH_TUPLE=	abseil:abseil-cpp:5650e9cf76d3be4318d5fa3af38ee483ddfd5e4a:abseil_abseil_cpp/contrib/abseil-cpp \
		ClickHouse:boost:e24b1b25e3349236a3c5aac792e3294f62eda1f2:ClickHouse_boost/contrib/boost \
		c-ares:c-ares:bc91829cce983a35ec01f5dbc05465858a3df469:c_ares_c_ares/contrib/c-ares \
		ClickHouse:cctz:fa5fe114a87a34c055853adf54dde305979acea0:ClickHouse_cctz/contrib/cctz \
		ClickHouse:clickhouse-clickstack:f5232dc36db0f151c6a19a770710fbeebfd9051b:ClickHouse_clickhouse_clickstack/contrib/clickstack \
		RoaringBitmap:CRoaring:f2b1a55bcfa49ec986539b05b603e26a3adcc95c:RoaringBitmap_CRoaring/contrib/croaring \
		ClickHouse:double-conversion:4f7a25d8ced8c7cf6eee6fd09d6788eaa23c9afe:ClickHouse_double_conversion/contrib/double-conversion \
		fastfloat:fast_float:34164f547b7df3f5d794ff67e9f885c36819ebfc:fastfloat_fast_float/contrib/fast_float \
		ClickHouse:fastops:e2fbb015ae99e031eaf0223cd2d5d09ca63cfedb:ClickHouse_fastops/contrib/fastops \
		ClickHouse:fmt:4d9c4a8580235ba0b22fc6dbf70bcd29eb3ca84c:ClickHouse_fmt/contrib/fmtlib \
		ClickHouse:jemalloc:9e5a679b18b9c8d6b7f6fc319cb63808e88bc5ba:ClickHouse_jemalloc/contrib/jemalloc \
		ridiculousfish:libdivide:01526031eb79375dc85e0212c966d2c514a01234:ridiculousfish_libdivide/contrib/libdivide \
		GNOME:libxml2:96498992efa48d52b0e8b83058bd88dbdaf153c1:GNOME_libxml2/contrib/libxml2 \
		ClickHouse:llvm-project:357dcd8fc15b7c8b914c026d9087add945ea4e54:ClickHouse_llvm_project/contrib/llvm-project \
		lz4:lz4:aa4647fad575d01a874aaaadcdbe8e6a40e072f5:lz4_lz4/contrib/lz4 \
		Neargye:magic_enum:1a1824df7ac798177a521eed952720681b0bf482:Neargye_magic_enum/contrib/magic_enum \
		danlark1:miniselect:be0af6bd0b6eb044d1acc4f754b229972d99903a:danlark1_miniselect/contrib/miniselect \
		morton-nd:morton-nd:3795491a4aa3cdc916c8583094683f0d68df5bc0:morton_nd_morton_nd/contrib/morton-nd \
		ClickHouse:NuRaft:e566c96a2eab5a1411d7687809da2e141ecfc1f2:ClickHouse_NuRaft/contrib/NuRaft \
		ClickHouse:re2:1f24555c97150767d65aa77fde8ddd029d2bb97c:ClickHouse_re2/contrib/re2 \
		ClickHouse:replxx:191e04e43b1ed72289adfe7d2b3fd59b4fb4e78b:ClickHouse_replxx/contrib/replxx \
		ClickHouse:simdjson:e95c118160780c2b808d86953938ce40b445d764:ClickHouse_simdjson/contrib/simdjson \
		sparsehash:sparsehash-c11:cf0bffaa456f23bc4174462a789b90f8b6f5f42f:sparsehash_sparsehash_c11/contrib/sparsehash-c11 \
		ClickHouse:StringZilla:15c292ec71db5c0e3d05f3bd693a6b5ec9429db8:ClickHouse_StringZilla/contrib/StringZilla \
		ClickHouse:sysroot:caf9c9f560e5a06295d961860ed717fe169e8cef:ClickHouse_sysroot/contrib/sysroot \
		wangyi-fudan:wyhash:991aa3dab624e50b066f7a02ccc9f6935cc740ec:wangyi_fudan_wyhash/contrib/wyhash \
		Cyan4973:xxHash:bbb27a5efb85b92a0486cf361a8635715a53f6ba:Cyan4973_xxHash/contrib/xxHash \
		tukaani-project:xz:4b73f2ec19a99ef465282fbce633e8deb33691b3:tukaani_project_xz/contrib/xz \
		ClickHouse:zlib-ng:a7943f5947a9533b4efbbf48915764ac73211431:ClickHouse_zlib_ng/contrib/zlib-ng \
		vitaut:zmij:b490231ab0cd976b8e3a6e3b442c7eeee22fe05d:vitaut_zmij/contrib/zmij \
		ClickHouse:zstd:1663170820f4825123ddfc4976223ad2c78b21cc:ClickHouse_zstd/contrib/zstd \
		hellobertrand:zxc:e568d1967309fd5d160f45f2fdabcbff6ab3f058:hellobertrand_zxc/contrib/zxc
USE_RC_SUBR=	clickhouse clickhouse_keeper

BINARY_ALIAS=	find=gfind grep=ggrep

# the flags of this tree (USES=cmake gives CMAKE_C_FLAGS, CMAKE_CXX_FLAGS and the linker flags)
# and those of ClickHouse after them: its PreLoad.cmake refuses any (files/patch-PreLoad.cmake: on
# Linux only, as the official port). The linker of llvm${AZBSD_CLANG} (Mk/bsd.overlay.mk), by
# its path: ClickHouse looks for ld.lld
# only on Linux. Compile jobs: ClickHouse counts 2.5 GB a compile and 5 GB a link
# (cmake/limit_jobs.cmake) of the whole memory of the machine, not of the 40 GB of the jail of
# the builds: at most 14 compiles (35 GB) and one link. The OpenSSL of USES=ssl (above).
CMAKE_ARGS=	-DCOMPILER_CACHE=disabled \
		-DLINKER_NAME=${LOCALBASE}/bin/ld.lld${AZBSD_CLANG} \
		-DPARALLEL_COMPILE_JOBS=${MAKE_JOBS_NUMBER:C/^([0-9]{3,}|[2-9][0-9]|1[5-9])$/14/} \
		-DPARALLEL_LINK_JOBS=1 \
		-DAZBSD_OPENSSL_INCLUDE_DIR=${WRKDIR}/openssl-include \
		-DAZBSD_OPENSSL_CRYPTO_LIBRARY=${OPENSSLLIB}/libcrypto.so \
		-DAZBSD_OPENSSL_SSL_LIBRARY=${OPENSSLLIB}/libssl.so
CMAKE_ON=	ENABLE_CLICKHOUSE_KEEPER ENABLE_CLICKHOUSE_KEEPER_CLIENT ENABLE_FASTOPS \
		ENABLE_JEMALLOC ENABLE_NURAFT ENABLE_SIMDJSON
# WERROR: a new compiler warns where upstream's does not; the git-import of 26.8 is built
# whatever ENABLE_CLICKHOUSE_GIT_IMPORT says
CMAKE_OFF=	ENABLE_BLAKE3 ENABLE_CLICKHOUSE_KEEPER_CONVERTER ENABLE_DWARF_PARSER \
		ENABLE_EMBEDDED_COMPILER ENABLE_LIBFIU ENABLE_LIBRARIES ENABLE_RUST \
		ENABLE_TESTS ENABLE_UTILS ENABLE_XRAY WERROR
# not install/strip of USES=cmake: a strip of all the symbols (above)
INSTALL_TARGET=	install

CONFLICTS_INSTALL=	clickhouse clickhouse-devel clickhouse[0-9]*

# the releases of 26.8 (freebsd/upstream.conf of azsupport/php-src)
PORTSCOUT=	limit:^v26\.8\.

USERS=		clickhouse
GROUPS=		clickhouse

# tools/debug-check.sh: bin/clickhouse keeps its symbol table on purpose (above)
PKG_NOTES+=	azbsd_symtab
PKG_NOTE_azbsd_symtab=	${PREFIX}/bin/clickhouse

.include <bsd.port.pre.mk>

# the level of the build: -march=x86-64-v<level> -mpclmul of ClickHouse (cmake/cpu_features.cmake)
.if ${CPUTYPE:U:Mx86-64-v[234]}
CMAKE_ARGS+=	-DX86_ARCH_LEVEL=${CPUTYPE:S/x86-64-v//}
.endif

.if "${CLICKHOUSE_COMMIT_OF}" != "${DISTVERSION}"
BROKEN=		CLICKHOUSE_COMMIT is the commit of the tag of ${CLICKHOUSE_COMMIT_OF}, not of ${DISTVERSION}
.endif

# The version of the release, written as the CI of ClickHouse writes it before its builds
# (ci/jobs/build_clickhouse.py, ci/jobs/scripts/clickhouse_version.py; nixpkgs does the same):
# cmake/autogenerated_versions.txt of a tag has the version of the commit that bumped it, with
# the tweak 1 (26.8.70.1 in the tag of 26.8.70.13), and that commit; the release has the tweak of
# its tag (the commits after the bump), its describe and its commit. version(),
# system.build_options, clickhouse --version and the logs show it.
post-patch:
	@${REINPLACE_CMD} -e 's|^SET(VERSION_GITHASH .*|SET(VERSION_GITHASH ${CLICKHOUSE_COMMIT})|' \
		-e 's|^SET(VERSION_DESCRIBE .*|SET(VERSION_DESCRIBE ${DISTVERSIONPREFIX}${DISTVERSION}${DISTVERSIONSUFFIX})|' \
		-e 's|^SET(VERSION_STRING .*|SET(VERSION_STRING ${DISTVERSION})|' \
		${WRKSRC}/cmake/autogenerated_versions.txt
	@${REINPLACE_CMD} -e 's|/var/lib/clickhouse|/var/db/clickhouse|g; s|/var/log/clickhouse-server|/var/log/clickhouse|g; s|/etc/clickhouse-server|${PREFIX}/etc/clickhouse-server|g' \
		-e 's|^\( *\)\(<mysql_port>9004</mysql_port>\)|\1<!-- \2 -->|; s|^\( *\)\(<postgresql_port>9005</postgresql_port>\)|\1<!-- \2 -->|' \
		${WRKSRC}/programs/server/config.xml
	@${REINPLACE_CMD} -e 's|/var/lib/clickhouse/coordination|/var/db/clickhouse-keeper/coordination|g; s|/etc/clickhouse-keeper|${PREFIX}/etc/clickhouse-keeper|g; s|/etc/clickhouse-server|${PREFIX}/etc/clickhouse-server|g' \
		${WRKSRC}/programs/keeper/keeper_config.xml
	@${REINPLACE_CMD} -e 's|/etc/clickhouse-client/|${PREFIX}/etc/clickhouse-client/|' \
		${WRKSRC}/programs/client/clickhouse-client.xml
	@${REINPLACE_CMD} -e 's|^ROOT_PATH=.*|ROOT_PATH=${WRKSRC}|' ${WRKSRC}/utils/list-licenses/list-licenses.sh
	@${REINPLACE_CMD} -e '/clickhouse-docker-init/d; /add_subdirectory (docker-init)/d' ${WRKSRC}/programs/CMakeLists.txt
	@${REINPLACE_CMD} -e '/mainEntryClickHouseDockerInit/d' ${WRKSRC}/programs/main.cpp

pre-configure:
	${MKDIR} ${WRKDIR}/openssl-include
	${LN} -sf ${OPENSSLINC}/openssl ${WRKDIR}/openssl-include/openssl

post-install:
	${RM} ${STAGEDIR}${PREFIX}/bin/chdig ${STAGEDIR}${PREFIX}/bin/clickhouse-chdig
	${RM} -r ${STAGEDIR}${PREFIX}/lib/debug
	${LOCALBASE}/llvm${AZBSD_CLANG}/bin/llvm-strip --strip-debug --remove-section=.comment \
		--remove-section=.note ${STAGEDIR}${PREFIX}/bin/clickhouse
.for f in clickhouse-client/config.xml clickhouse-keeper/keeper_config.xml \
	clickhouse-server/config.xml clickhouse-server/users.xml
	${MV} ${STAGEDIR}${PREFIX}/etc/${f} ${STAGEDIR}${PREFIX}/etc/${f}.sample
.endfor
	${MKDIR} ${STAGEDIR}/var/db/clickhouse ${STAGEDIR}/var/db/clickhouse-keeper \
		${STAGEDIR}/var/log/clickhouse ${STAGEDIR}/var/log/clickhouse-keeper \
		${STAGEDIR}/var/run/clickhouse
	@${SETENV} HARDENING_CHECK_WARN=yes ${SH} ${.CURDIR:H:H}/tools/hardening-check.sh ${STAGEDIR}${PREFIX}/bin

.include <bsd.port.post.mk>
