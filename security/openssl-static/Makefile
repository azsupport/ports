# security/openssl-static of azsupport/ports: the static libssl.a and libcrypto.a of security/openssl and their
# headers, built by its Makefile (MASTERDIR: the same version, options and patch) with AZBSD_OPENSSL_STATIC, in a
# directory of their own (lib/openssl-static, include/openssl-static), for ports-mgmt/pkg alone, which links
# them into pkg, pkg-static and libpkg.so.4 with their symbols hidden (aZ, 14.12.2026 03:28: «давай так» to «Наш
# OpenSSL и наш libarchive вшиваются внутрь со скрытыми символами, в процессе pkg остаётся одна OpenSSL — наша»;
# the archives from a build port that does not go to the servers: the advice of
# ports/research/261214-pkg-openssl-libarchive.md of azsupport/azsupport, with no objection at 05:41). A package to
# build with: no port depends on it to run, and the package pkg depends on no package; the OpenSSL of the
# servers is the shared one of security/openssl. A change of security/openssl changes the hash of this port
# (its MASTERDIR) and so that of ports-mgmt/pkg, which builds again with it.
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PKGNAMESUFFIX=	-static
AZBSD_OPENSSL_STATIC=	yes

MASTERDIR=	${.CURDIR}/../openssl
DESCR=		${.CURDIR}/pkg-descr
PLIST=		${.CURDIR}/pkg-plist

.include "${MASTERDIR}/Makefile"
