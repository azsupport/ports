# ports-mgmt/pkg of azsupport/ports: the official port (Mk/azbsd-official.mk), pkg 2.9.4, the
# package manager of the servers from the repository azbsd, on the OpenSSL of security/openssl
# of this tree (aZ, 12.12.2026 23:27: no official package on the servers, «если только pkg, да и
# то в теории можно и в наши порты тоже добавить»; 23:32: «делац нашим портом заликонванным на
# наши либы»; 23:23: «линкуй весь ссл на наш порт openssl, а не на базу»):
# - pkg and libpkg.so.4 (and net-mgmt/net-snmp, which links libpkg) take libssl.so.17 and
#   libcrypto.so.17 of security/openssl (USES=ssl; its headers and libraries first: CPPFLAGS and
#   LDFLAGS, which the configure of pkg and its makefiles take from the environment), checked in
#   post-stage;
# - pkg-static, the program with no shared library (the way back when a library of pkg is
#   gone, and the program the framework of the ports registers packages with), links the static
#   libssl.a and libcrypto.a of the base system: security/openssl has no static libraries (one
#   OpenSSL in a process, ports/research/261212-openssl-port.md of azsupport/azsupport), and the
#   static libarchive of the base system it links calls the libcrypto of the base system anyway;
# - the other libraries as the official package: libarchive, libz, libbz2, liblzma,
#   libprivatezstd, libmd, libutil, libjail and libelf of the base system (this tree has no port
#   of them); SQLite 3.54.1, libucl 0.9.0, Lua 5.4.9, picosat 965, libfetch, libecc, libder,
#   BLAKE2, linenoise and yxml bundled (pkg has no switch for a library of the system there).
# The builds of this tree keep the official package pkg for the PKG_DEPENDS of every port
# (AZBSD_TOOLS_OFFICIAL of tools/build.sh): this port needs security/openssl, which needs pkg
# to be packaged, and a change of it builds again only what links libpkg (net-mgmt/net-snmp).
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
# no dependency by a package name: the official port registers with the pkg-static of its own
# build (PKG_BIN), which is not there yet when the framework looks for them (PKG_INFO)
USES=		ssl
CPPFLAGS+=	-I${OPENSSLINC}
LDFLAGS+=	-L${OPENSSLLIB}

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
		[ "$$n" = "libcrypto.so.${OPENSSL_SHLIBVER} libssl.so.${OPENSSL_SHLIBVER} " ] || \
			{ ${ECHO_MSG} "===>  $$f links $${n:-no libssl and libcrypto}, not libcrypto.so.${OPENSSL_SHLIBVER} and libssl.so.${OPENSSL_SHLIBVER} of security/openssl alone"; exit 1; }; \
	done; \
	if /usr/bin/readelf -d sbin/pkg-static | ${GREP} -q NEEDED; then \
		${ECHO_MSG} "===>  sbin/pkg-static links shared libraries: $$(/usr/bin/readelf -d sbin/pkg-static | ${GREP} NEEDED | ${TR} -s ' ' | ${TR} '\n' ' ')"; exit 1; \
	fi

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
