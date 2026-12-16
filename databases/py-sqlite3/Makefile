# databases/py-sqlite3 of azsupport/ports: the module sqlite3 of Python (_sqlite3),
# the package py312-sqlite3 of our lang/python312 (aZ, 11.11.2026), on the SQLite
# of azbsd, databases/sqlite3 of this tree under the official name of its package (our
# ports link each other's shared libraries: aZ, 10.11.2026; until 14.12.2026 azbsd/sqlite3
# with the run path /usr/local/azbsd/lib). The official port (its
# flavours: every version of Python, py312 the default one, which tools/build.sh
# builds; pyproject.toml, pkg-descr) with its setup.py made from setup.py.in: the
# include directory and the library of LOCALBASE instead of those of the prefix of Python,
# no run path, and the test of sqlite3_load_extension on that libsqlite3 (azbsd builds it
# with --enable-load-extension, as the official databases/sqlite3). The source is
# Python of the official tree (the distinfo of its lang/python3XX; for py312 the
# same as that of our lang/python312).
# Copyright (c) aZBSD.com, https://azbsd.com; aZsupport.com, https://azsupport.com (BSD-2-Clause, as the ports of FreeBSD)

PORTNAME=	sqlite3
DISTVERSION=	${PYTHON_DISTVERSION}
PORTREVISION=	${AZBSD_STAMP:U0}
CATEGORIES=	databases python
MASTER_SITES=	PYTHON/ftp/python/${DISTVERSION}
PKGNAMEPREFIX=	${PYTHON_PKGNAMEPREFIX}
DISTNAME=	Python-${DISTVERSION}
DIST_SUBDIR=	python

MAINTAINER=	github@azsupport.com
COMMENT=	Standard Python binding to the SQLite3 library (Python ${PYTHON_VER}) (of azsupport/ports)
WWW=		https://docs.python.org/3/library/sqlite3.html \
		https://github.com/azsupport/ports

LICENSE=	PSFL
LICENSE_FILE=	${WRKDIR}/Python-${DISTVERSION}/LICENSE

# the SQLite of azbsd, to build and to run
BUILD_DEPENDS=	${PYTHON_PKGNAMEPREFIX}setuptools>0:devel/py-setuptools@${PY_FLAVOR} \
		${PYTHON_PKGNAMEPREFIX}wheel>0:devel/py-wheel@${PY_FLAVOR}
LIB_DEPENDS=	libsqlite3.so:databases/sqlite3

USES=		compiler:c11 python tar:xz
USE_PYTHON=	allflavors autoplist pep517

DISTINFO_FILE=	${PORTSDIR}/lang/python${PYTHON_BASESUFFIX}/distinfo
WRKSRC_SUBDIR=	Modules

SUB_LIST+=	DISTVERSION=${DISTVERSION} \
		LOCALBASE=${LOCALBASE}
SUB_FILES=	pyproject.toml setup.py
PLIST_FILES=	${PYTHONPREFIX_LIBDIR:S;${PREFIX}/;;}/lib-dynload/_sqlite3${PYTHON_SOABI}.so

PORTSCOUT=	ignore:1

pre-configure:
	@${MV} ${WRKDIR}/setup.py ${WRKDIR}/pyproject.toml ${WRKSRC}

post-install:
	@${STRIP_CMD} ${STAGEDIR}${PYTHONPREFIX_SITELIBDIR}/_sqlite3${PYTHON_SOABI}.so
	# lib-dynload is the expected location
	@${MKDIR} ${STAGEDIR}${PYTHONPREFIX_LIBDIR}/lib-dynload
	@(cd ${STAGEDIR}${PYTHONPREFIX_LIBDIR}/lib-dynload && ${LN} -s ../site-packages/_sqlite3${PYTHON_SOABI}.so)
# _sqlite3: the libsqlite3 of azbsd, and no run path but ${LOCALBASE}/lib (none of the
# shared tree /usr/local/azbsd of before 14.12.2026, which a Python of then gave its
# extensions by its LDFLAGS)
	@${READELF} -d ${STAGEDIR}${PYTHONPREFIX_SITELIBDIR}/_sqlite3${PYTHON_SOABI}.so | \
		${GREP} -q 'Shared library: \[libsqlite3\.so' || \
		{ ${ECHO_MSG} "_sqlite3${PYTHON_SOABI}.so does not link libsqlite3"; ${FALSE}; }
	@rp="$$(${READELF} -d ${STAGEDIR}${PYTHONPREFIX_SITELIBDIR}/_sqlite3${PYTHON_SOABI}.so | \
		${SED} -n 's/.*[Ll]ibrary r[a-z]*path: \[\(.*\)\].*/\1/p')"; \
	for p in $$(${ECHO_CMD} "$$rp" | ${TR} ':' ' '); do \
		[ "$$p" = ${LOCALBASE}/lib ] || { ${ECHO_MSG} "_sqlite3${PYTHON_SOABI}.so: the run path $$rp"; exit 1; }; \
	done

do-test:
	@${PYTHON_CMD} -c 'import sqlite3'  # minimal smoke test

.include <bsd.port.mk>
