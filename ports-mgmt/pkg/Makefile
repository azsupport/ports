# ports-mgmt/pkg of azsupport/ports: the official port (Mk/azbsd-official.mk), pkg 2.9.4, the
# package manager of the servers from the repository azbsd (aZ, 12.12.2026 23:27: no official package
# on the servers, «если только pkg, да и то в теории можно и в наши порты тоже добавить»; 23:32:
# «делац нашим портом заликонванным на наши либы»):
# - pkg and libpkg.so.4 take libssl and libcrypto of the base system, as the official package, not
#   those of security/openssl (aZ 12.12.2026 23:23: «линкуй весь ссл на наш порт openssl»): the
#   package pkg can depend on no package (the official port registers it with the pkg-static of its
#   own build, PKG_BIN, before the framework can look for one), pkg(7) of the base system bootstraps
#   it alone (pkg-static add of the one file) and pkg upgrades itself before the other packages; with
#   libssl.so.17 pkg stopped wherever security/openssl was not installed yet: the root of the tests of
#   the full check 49101518949 (13.12.2026, «Shared object "libssl.so.17" not found, required by
#   "pkg"»), and so a new server and the first upgrade from the official packages. The OpenSSL of
#   this tree in pkg comes with libarchive of this tree, in a way that keeps pkg running with no other
#   package (ROADMAP of azsupport/azsupport); post-stage checks the OpenSSL of the base system;
# - pkg-static, the program with no shared library (the way back when a library of pkg is
#   gone, and the program the framework of the ports registers packages with), links the static
#   libssl.a and libcrypto.a of the base system: security/openssl has no static libraries (one
#   OpenSSL in a process, ports/research/261212-openssl-port.md of azsupport/azsupport);
# - the other libraries as the official package: libarchive, libz, libbz2, liblzma,
#   libprivatezstd, libmd, libutil, libjail and libelf of the base system (this tree has no port
#   of them); SQLite 3.54.1, libucl 0.9.0, Lua 5.4.9, picosat 965, libfetch, libecc, libder,
#   BLAKE2, linenoise and yxml bundled (pkg has no switch for a library of the system there).
# The builds of this tree keep the official package pkg for the PKG_DEPENDS of every port
# (AZBSD_TOOLS_OFFICIAL of tools/build.sh); no port of this tree links libpkg (net-mgmt/net-snmp
# without it since 13.12.2026).
# The C by GCC 16 of this tree (Mk/Uses/azgcc.mk by AZBSD_USES; rule 1 of
# docs/compiler-choice/decision.md of azsupport/azsupport, aZ 27.11.2026): pkg 2.9.4 built by clang
# 19, clang 23 and GCC 16 with the flags of the ports and timed on the catalog of our repository
# and the official one, 9 rounds (13.12.2026, jail.yml 49097727246; its analysis
# ports/research/261213-compiler-boost-pkg.md there): GCC 16 faster than clang 23 in every round on
# what pkg spends its time on, the catalog read by pkg update (-5.5 % ours, -4.8 % the official
# one) and pkg audit (-8.5 %), within the spread on rquery, search and the solver (install -n,
# upgrade -n). GNU ld (the binutils of GCC) with the -Wl,--as-needed of its configure keeps a
# library only when an object before it calls it, and mk/lib.mk of pkg links libpkg.so.4 with its
# libraries before its objects: libutil and libelf were left out of its NEEDED (lld keeps them,
# jail.yml 49097876519), and a program that loads libpkg.so.4 without them (snmpd of
# net-mgmt/net-snmp) would stop on their symbols (BIND_NOW). post-configure takes -Wl,--as-needed
# out of libpkg/Makefile, post-stage checks the NEEDED of libpkg.so.4.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	ports-mgmt/pkg
AZBSD_USES=	azgcc

post-configure:
	@${REINPLACE_CMD} -e 's/-Wl,--as-needed//' ${WRKSRC}/libpkg/Makefile
	@if ${GREP} -q -e '--as-needed' ${WRKSRC}/libpkg/Makefile; then \
		${ECHO_MSG} "===>  libpkg/Makefile: -Wl,--as-needed is still there"; exit 1; fi

post-stage:
	@cd ${STAGEDIR}${PREFIX} || exit 1; \
	n="$$(/usr/bin/readelf -d lib/libpkg.so.4 | ${GREP} -c -E 'NEEDED.*\[lib(elf|util)\.so\.[0-9]+\]')"; \
	[ "$$n" = 2 ] || { ${ECHO_MSG} "===>  lib/libpkg.so.4 needs $$n of libelf and libutil, not both (-Wl,--as-needed of GNU ld)"; exit 1; }; \
	for f in sbin/pkg lib/libpkg.so.4; do \
		d="$$(/usr/bin/readelf -d "$$f")" || exit 1; \
		n="$$(printf '%s\n' "$$d" | ${SED} -n -E 's/.*NEEDED.*\[(lib(ssl|crypto)\.so\.[0-9]+)\].*/\1/p' | ${SORT} | ${TR} '\n' ' ')"; \
		[ -n "$$n" ] || { ${ECHO_MSG} "===>  $$f links no libssl and no libcrypto"; exit 1; }; \
		for l in $$n; do \
			[ -e /lib/$$l ] || [ -e /usr/lib/$$l ] || \
				{ ${ECHO_MSG} "===>  $$f links $$l, not of the OpenSSL of the base system (/lib, /usr/lib)"; exit 1; }; \
			[ ! -e ${LOCALBASE}/lib/$$l ] || \
				{ ${ECHO_MSG} "===>  $$f links $$l, which ${LOCALBASE}/lib has too (security/openssl)"; exit 1; }; \
		done; \
	done; \
	if /usr/bin/readelf -d sbin/pkg-static | ${GREP} -q NEEDED; then \
		${ECHO_MSG} "===>  sbin/pkg-static links shared libraries: $$(/usr/bin/readelf -d sbin/pkg-static | ${GREP} NEEDED | ${TR} -s ' ' | ${TR} '\n' ' ')"; exit 1; \
	fi

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
