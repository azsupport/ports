# devel/mongo-c-driver130 of azsupport/ports: the C driver of MongoDB, its branch 1.30 (the last of the 1.x line),
# libbson-1.0 and libmongoc-1.0, the shared libraries of the MongoDB driver of PHP of the 1.x line of this tree
# (databases/phpXY-mongodb: mongodb 1.7.5 for PHP 5.6, 1.20.1 for 7.4, 1.21.16 for 8.1 to 8.5), which link them
# dynamically (aZ, 13.12.2026: the ports link the libraries of this tree) in the place of the copies each release
# bundles (libmongoc 1.16.2, 1.28.1, 1.30.17). The official devel/libbson and devel/mongo-c-driver are of the 2.x
# line (2.5.7 at the pin: libbson2, libmongoc2), which the 1.x line of the PHP driver does not take; they were of the
# 1.x line up to 1.30.8 (freebsd-ports b5af77a70e and 8509a36ab7, 26.06.2026; 2.x since 98c9dd0550 and 0336476792):
# this port follows them, with 1.30.17 (25.11.2026), the newest release of the branch 1.30, both libraries in one
# port as one build of upstream. Beside the official 2.x packages: no file in common (libbson-1.0, libmongoc-1.0,
# include/libbson-1.0, include/libmongoc-1.0, their pkg-config and CMake files; share/mongo-c-driver without a version
# directory). The archive is the asset of the release on GitHub: the files of the tag 1.30.17 (0fe08e46860d) and
# VERSION_CURRENT, cyclonedx.sbom.json and ssdlc_compliance_report.md.
# The options (aZ, 15.12.2026 17:12: those of the server build of the PHP driver without snappy; 17:18: no
# client-side encryption):
# - TLS and the crypto of SCRAM on the OpenSSL of security/openssl of this tree (USES=ssl);
# - no client-side encryption: no libmongocrypt (MongoDB\Driver\ClientEncryption and the option autoEncryption of
#   the PHP driver throw an exception);
# - no SASL (Cyrus: Kerberos, GSSAPI);
# - the compression of the wire protocol by the zlib of the base system and the zstd of archivers/zstd; no snappy;
# - SASLprep of SCRAM-SHA-256 (passwords with characters outside ASCII) on the utf8proc of textproc/utf8proc, not the
#   copy of utf8proc 2.8.0 libmongoc bundles;
# - SRV (mongodb+srv://) on res_nsearch() of the libc;
# - the MONGODB-AWS authentication on (the default with TLS, as in the bundled builds of the driver);
# - no static libraries, tests, examples, manual pages or HTML documentation; no automatic initialization (a
#   deprecated constructor of GCC builds: the PHP driver calls mongoc_init() itself).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	mongo-c-driver
DISTVERSION=	1.30.17
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	devel databases
MASTER_SITES=	https://github.com/mongodb/mongo-c-driver/releases/download/${DISTVERSION}/
PKGNAMESUFFIX=	130

MAINTAINER=	github@azsupport.com
COMMENT=	C driver for MongoDB, branch 1.30 (libbson-1.0 and libmongoc-1.0)
WWW=		https://github.com/mongodb/mongo-c-driver

LICENSE=	APACHE20
LICENSE_FILE=	${WRKSRC}/COPYING

LIB_DEPENDS=	libutf8proc.so:textproc/utf8proc \
		libzstd.so:archivers/zstd

USES=		cmake cpe pkgconfig ssl
CPE_VENDOR=	mongodb
CPE_PRODUCT=	c_driver
USE_LDCONFIG=	yes

CMAKE_ARGS=	-DENABLE_SSL=OPENSSL \
		-DENABLE_SASL=OFF \
		-DENABLE_SNAPPY=OFF \
		-DENABLE_ZLIB=SYSTEM \
		-DENABLE_ZSTD=ON \
		-DENABLE_CLIENT_SIDE_ENCRYPTION=OFF \
		-DENABLE_MONGODB_AWS_AUTH=ON \
		-DENABLE_STATIC=OFF \
		-DOPENSSL_ROOT_DIR=${OPENSSLBASE}
CMAKE_ON=	ENABLE_MONGOC \
		ENABLE_SHARED \
		ENABLE_SRV
CMAKE_OFF=	BUILD_TESTING \
		ENABLE_AUTOMATIC_INIT_AND_CLEANUP \
		ENABLE_CRYPTO_SYSTEM_PROFILE \
		ENABLE_EXAMPLES \
		ENABLE_HTML_DOCS \
		ENABLE_MAN_PAGES \
		ENABLE_RDTSCP \
		ENABLE_SHM_COUNTERS \
		ENABLE_TESTS \
		ENABLE_UNINSTALL \
		USE_BUNDLED_UTF8PROC \
		USE_SYSTEM_LIBBSON

# OpenSSL 3 of security/openssl: the API of 3.0, as the official port sets it for OpenSSL 3
CFLAGS+=	-DOPENSSL_API_COMPAT=0x30000000L

PLIST_SUB=	VERSION=${DISTVERSION}

.include <bsd.port.mk>
