# ports-mgmt/pkg of azsupport/ports: the official port (Mk/azbsd-official.mk), pkg 2.9.4, the
# package manager of the servers from the repository azbsd (aZ, 12.12.2026 23:27: no official package
# on the servers, «если только pkg, да и то в теории можно и в наши порты тоже добавить»; 23:32:
# «делац нашим портом заликонванным на наши либы»), static by design on the OpenSSL and the libarchive
# of this tree (aZ, 14.12.2026 03:28: «давай так» to «Наш OpenSSL и наш libarchive вшиваются внутрь со
# скрытыми символами, в процессе pkg остаётся одна OpenSSL — наша»; 05:41: the options of libarchive;
# ports/research/261214-pkg-openssl-libarchive.md and 261214-pkg-static-impl.md of azsupport/azsupport):
# - why static: the package pkg has to work with no other package, as the official one. pkg(7) of the
#   base system bootstraps it alone (pkg-static add of the one file, without -M: a dependency it does not
#   find beside the file, or a library of shlibs_required that is neither of the base system nor of an
#   installed package, stops it), and pkg upgrades itself first and alone (the solver takes the new pkg
#   without its dependencies). With libssl.so.17 of security/openssl pkg stopped wherever that was not
#   installed yet: the root of the tests of the full check 49101518949 (13.12.2026, «Shared object
#   "libssl.so.17" not found, required by "pkg"»), and so would a new server and the first upgrade from
#   the official packages. (Until 14.12.2026 this comment said the cause was the pkg-static of its own
#   build, PKG_BIN, registering the package before the framework looks for its dependencies: the code of
#   the framework does not say so, the manifest would have them; the cause is pkg(7) and the upgrade.)
# - pkg, pkg-static and libpkg.so.4 link the static libssl.a and libcrypto.a of security/openssl-static
#   (OpenSSL 3.5 of security/openssl, the same build), libarchive.a of archivers/libarchive (3.8.11, with
#   zstd and iconv of this tree), libiconv.a of converters/libiconv-static, libzstd.a of archivers/zstd and
#   libbrotlienc.a, libbrotlidec.a and libbrotlicommon.a of archivers/brotli (STATIC; under libcrypto.a, the
#   certificate compression); liblzma, libbz2, libz, libmd, libutil, libelf and libc of the base system as
#   the official package (shared for pkg and libpkg.so.4, static for pkg-static). One OpenSSL in the process
#   of pkg, ours (the libcrypto.so.35 of the base system came with its libarchive.so.7); the package depends on
#   no package, its shlibs_required are of the base system alone.
# - how: the configure and the makefiles of pkg link -larchive, -lssl and -lcrypto (with libarchive.pc and
#   openssl.pc they would take the shared ones, -lprivatezstd of the base system for pkg-static); pre-configure
#   writes a directory first in -L (AZBSD_PKG_STATIC) with libssl.a (a link) and libcrypto.a and libarchive.a
#   as linker scripts (GROUP of the archives each needs, and -lz, -llzma, -lbz2, -lpthread of the base
#   system), so that the same -l give the archives to pkg, pkg-static, libpkg.so.4 and the checks of configure
#   (archive_read_open, archive_write_add_filter_zstd: pkg writes packages with zstd);
#   -Wl,--exclude-libs of these archives hides their symbols in pkg (-Wl,--export-dynamic, for the modules
#   of pkg), the version script of libpkg.so.4 (local: *) in it; mk/lib.mk links libpkg.so.4 with its
#   libraries before its objects, which a static archive does not serve (its members are taken for what is
#   undefined before it): post-patch puts the objects first; -lprivatezstd out of src/Makefile (our libzstd.a
#   has the symbols first; no second zstd in pkg-static); the headers of security/openssl-static and archive.h
#   and archive_entry.h of archivers/libarchive (copied into AZBSD_PKG_STATIC/include, so that no other header
#   of ${LOCALBASE}/include comes before the bundled ones of pkg) before those of the base system;
# - BUILD_DEPENDS by files: the dependencies by name of a package would ask the pkg of PKG_BIN, the
#   pkg-static of this build, which is not there before the build (ports/research/261213-pkg-port.md);
# - SQLite 3.54.1, libucl 0.9.0, Lua 5.4.9, picosat 965, libfetch, libecc, libder, BLAKE2, linenoise and yxml
#   bundled, as the official package (pkg has no switch for a library of the system there).
# The builds of this tree keep the official package pkg for the PKG_DEPENDS of every port
# (AZBSD_TOOLS_OFFICIAL of tools/build.sh); no port of this tree links libpkg (net-mgmt/net-snmp,
# which had it until 13.12.2026, left this tree on 15.12.2026: MRTG on the bsnmpd of the base).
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
# net-mgmt/net-snmp, then of this tree) would stop on their symbols (BIND_NOW). post-configure takes -Wl,--as-needed
# out of libpkg/Makefile, post-stage checks the NEEDED of libpkg.so.4.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

AZBSD_OFFICIAL=	ports-mgmt/pkg
AZBSD_USES=	azgcc

# The licences of what the package links in, beside that of pkg (BSD-2-Clause, the one LICENSE of the official
# port; libarchive is BSD-2-Clause as well): OpenSSL Apache 2.0, zstd BSD-3-Clause (of its BSD-3-Clause or GPLv2),
# brotli MIT, GNU libiconv LGPL-2.1+ (its library; the source of all of it is public, the distfiles and this tree)
.MAKEFLAGS:	LICENSE="BSD2CLAUSE APACHE20 BSD3CLAUSE LGPL21+ MIT" LICENSE_COMB=multi

# the archives pkg links (see above), by their files
_PKG_SSL_A=	${LOCALBASE}/lib/openssl-static/libssl.a
_PKG_CRYPTO_A=	${LOCALBASE}/lib/openssl-static/libcrypto.a ${LOCALBASE}/lib/libbrotlienc.a \
		${LOCALBASE}/lib/libbrotlidec.a ${LOCALBASE}/lib/libbrotlicommon.a ${LOCALBASE}/lib/libzstd.a
_PKG_ARCHIVE_A=	${LOCALBASE}/lib/libarchive.a ${LOCALBASE}/lib/libiconv-static/libiconv.a ${LOCALBASE}/lib/libzstd.a
_PKG_EXCLUDE=	libssl.a:libcrypto.a:libarchive.a:libiconv.a:libzstd.a:libbrotlienc.a:libbrotlidec.a:libbrotlicommon.a
AZBSD_PKG_STATIC=	${WRKDIR}/azbsd-static

BUILD_DEPENDS+=	${LOCALBASE}/lib/openssl-static/libcrypto.a:security/openssl-static \
		${LOCALBASE}/lib/libarchive.a:archivers/libarchive \
		${LOCALBASE}/lib/libiconv-static/libiconv.a:converters/libiconv-static \
		${LOCALBASE}/lib/libzstd.a:archivers/zstd \
		${LOCALBASE}/lib/libbrotlienc.a:archivers/brotli

CPPFLAGS+=	-I${LOCALBASE}/include/openssl-static -I${AZBSD_PKG_STATIC}/include
LDFLAGS+=	-L${AZBSD_PKG_STATIC} -Wl,--exclude-libs,${_PKG_EXCLUDE}

post-patch:
	@${REINPLACE_CMD} -e 's|$$(LDFLAGS) $$(LOCAL_LDFLAGS) $$(SH_PREFIX)$$@ -o $$@ $$(SHOBJS)|$$(LDFLAGS) $$(SH_PREFIX)$$@ -o $$@ $$(SHOBJS) $$(LOCAL_LDFLAGS)|' \
		${WRKSRC}/mk/lib.mk
	@if ! ${GREP} -q -F -e '-o $$@ $$(SHOBJS) $$(LOCAL_LDFLAGS)' ${WRKSRC}/mk/lib.mk; then \
		${ECHO_MSG} "===>  mk/lib.mk: the objects of libpkg.so.4 are not before its libraries"; exit 1; fi

pre-configure:
	@${MKDIR} ${AZBSD_PKG_STATIC}
	@for f in ${_PKG_SSL_A} ${_PKG_CRYPTO_A} ${_PKG_ARCHIVE_A}; do \
		[ -f "$$f" ] || { ${ECHO_MSG} "===>  no $$f"; exit 1; }; done
	@${MKDIR} ${AZBSD_PKG_STATIC}/include
	@${CP} ${LOCALBASE}/include/archive.h ${LOCALBASE}/include/archive_entry.h ${AZBSD_PKG_STATIC}/include/
	@${LN} -sf ${_PKG_SSL_A} ${AZBSD_PKG_STATIC}/libssl.a
	@${ECHO_CMD} 'GROUP ( ${_PKG_CRYPTO_A} -lz -lpthread )' > ${AZBSD_PKG_STATIC}/libcrypto.a
	@${ECHO_CMD} 'GROUP ( ${_PKG_ARCHIVE_A} ${_PKG_CRYPTO_A} -llzma -lbz2 -lz -lpthread )' > ${AZBSD_PKG_STATIC}/libarchive.a

post-configure:
	@${REINPLACE_CMD} -e 's/-Wl,--as-needed//' ${WRKSRC}/libpkg/Makefile
	@if ${GREP} -q -e '--as-needed' ${WRKSRC}/libpkg/Makefile; then \
		${ECHO_MSG} "===>  libpkg/Makefile: -Wl,--as-needed is still there"; exit 1; fi
	@${REINPLACE_CMD} -e 's/-lprivatezstd//' ${WRKSRC}/src/Makefile
	@if ${GREP} -q -e 'privatezstd' ${WRKSRC}/src/Makefile; then \
		${ECHO_MSG} "===>  src/Makefile: -lprivatezstd is still there"; exit 1; fi
	@if ! ${GREP} -q -E '^#define HAVE_ARCHIVE_WRITE_ADD_FILTER_ZSTD 1' ${WRKSRC}/pkg_config.h; then \
		${ECHO_MSG} "===>  configure found no archive_write_add_filter_zstd in libarchive.a"; exit 1; fi

# NEEDED of pkg and libpkg.so.4 of the base system alone (/lib, /usr/lib), libelf and libutil in that of
# libpkg.so.4; no symbol of the archives inside exported or needed from elsewhere (nm -D: the strong references;
# the weak ZSTD_trace_* of libzstd stay undefined by design); pkg-static with no shared library; pkg and pkg-static
# run with the OpenSSL and the libarchive of the headers they were built with
post-stage:
	@cd ${STAGEDIR}${PREFIX} || exit 1; \
	n="$$(/usr/bin/readelf -d lib/libpkg.so.4 | ${GREP} -c -E 'NEEDED.*\[lib(elf|util)\.so\.[0-9]+\]')"; \
	[ "$$n" = 2 ] || { ${ECHO_MSG} "===>  lib/libpkg.so.4 needs $$n of libelf and libutil, not both (-Wl,--as-needed of GNU ld)"; exit 1; }; \
	re='^(SSL_|TLS_|EVP_|OPENSSL_|OSSL_|ERR_|BIO_|PEM_|RSA_|X509|CRYPTO_|archive_|ZSTD_|Brotli|libiconv|locale_charset)'; \
	for f in sbin/pkg lib/libpkg.so.4; do \
		l="$$(/usr/bin/readelf -d "$$f" | ${SED} -n 's/.*NEEDED.*\[\(.*\)\].*/\1/p')" || exit 1; \
		for x in $$l; do \
			case "$$x" in lib*ssl.so* | libcrypto.so* | libarchive.so* | lib*zstd.so* | libbrotli* | libiconv* | libcharset* | liblz4*) \
				${ECHO_MSG} "===>  $$f links $$x (NEEDED $$(echo $$l))"; exit 1 ;; esac; \
			[ -e /lib/$$x ] || [ -e /usr/lib/$$x ] || \
				{ ${ECHO_MSG} "===>  $$f links $$x, not of the base system (/lib, /usr/lib)"; exit 1; }; \
		done; \
		d="$$(/usr/bin/nm -D --defined-only "$$f" | ${AWK} '{ print $$NF }' | ${GREP} -E "$$re" | ${HEAD} -n 5 | ${TR} '\n' ' ')"; \
		[ -z "$$d" ] || { ${ECHO_MSG} "===>  $$f exports symbols of the archives inside: $$d"; exit 1; }; \
		u="$$(/usr/bin/nm -D --undefined-only "$$f" | ${AWK} '$$1 == "U" { print $$2 }' | ${GREP} -E "$$re" | ${HEAD} -n 5 | ${TR} '\n' ' ')"; \
		[ -z "$$u" ] || { ${ECHO_MSG} "===>  $$f needs symbols of the archives from elsewhere: $$u"; exit 1; }; \
	done; \
	if /usr/bin/readelf -d sbin/pkg-static | ${GREP} -q NEEDED; then \
		${ECHO_MSG} "===>  sbin/pkg-static links shared libraries: $$(/usr/bin/readelf -d sbin/pkg-static | ${GREP} NEEDED | ${TR} -s ' ' | ${TR} '\n' ' ')"; exit 1; \
	fi; \
	eo="$$(${SED} -n 's/^#[[:space:]]*define[[:space:]][[:space:]]*OPENSSL_VERSION_STR[[:space:]][[:space:]]*"\([^"]*\)".*/\1/p' ${LOCALBASE}/include/openssl-static/openssl/opensslv.h)"; \
	ea="$$(${SED} -n 's/^#[[:space:]]*define[[:space:]][[:space:]]*ARCHIVE_VERSION_ONLY_STRING[[:space:]][[:space:]]*"\([^"]*\)".*/\1/p' ${LOCALBASE}/include/archive.h)"; \
	[ -n "$$eo" ] && [ -n "$$ea" ] || { ${ECHO_MSG} "===>  no version in opensslv.h ($$eo) or archive.h ($$ea)"; exit 1; }; \
	: > ${WRKDIR}/empty.conf; ${MKDIR} ${WRKDIR}/norepos; \
	for p in sbin/pkg sbin/pkg-static; do \
		v="$$(./$$p -C ${WRKDIR}/empty.conf -R ${WRKDIR}/norepos -vv 2>&1)"; \
		vo="$$(printf '%s\n' "$$v" | ${SED} -n 's/^openssl *: *OpenSSL \([^ ]*\).*/\1/p')"; \
		va="$$(printf '%s\n' "$$v" | ${SED} -n 's/^libarchive *: *libarchive \([^ ]*\).*/\1/p')"; \
		[ "$$vo" = "$$eo" ] && [ "$$va" = "$$ea" ] || \
			{ ${ECHO_MSG} "===>  $$p -vv: OpenSSL $$vo and libarchive $$va, not $$eo and $$ea"; exit 1; }; \
		${ECHO_MSG} "===>  $$p: OpenSSL $$vo, libarchive $$va, static"; \
	done

.include "${.CURDIR:H:H}/Mk/azbsd-official.mk"
